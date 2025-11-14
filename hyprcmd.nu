#!/usr/bin/env nu

def main [arg: string] {
    let clients = (hyprctl clients -j | from json)

    match $arg {
        foot => {
            let tag = "terminal"

            if ($clients | select class | all {$in.class != foot}) {
                hyprctl dispatch exec foot
                sleep 0.5sec
                hyprctl dispatch tagwindow -- +($tag) class:foot
                print "spawning"
            } else {
                let existing = ($clients | select workspace tags | where ($it.tags | length) > 0 | where $it.tags.0 has $tag)
                let active_workspace = (hyprctl activeworkspace -j | from json | $in.id)

                if not ($existing | is-empty) {

                    if ($existing.workspace.id.0 == $active_workspace) {
                        hyprctl dispatch movetoworkspacesilent 2,tag:($tag)
                    } else {
                        hyprctl dispatch movetoworkspace ($active_workspace),tag:($tag)
                    }
                }
            }
        },
    }
}
