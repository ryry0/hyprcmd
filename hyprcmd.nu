#!/usr/bin/env nu

def spawnrecall [prog: string, tag: string, delay: duration, selector: string, gtk?, alt_id?: string] {
    let clients = (hyprctl clients -j | from json)

    if ($clients | select ($selector) | all {($in | get ($selector)) != ($alt_id | default $prog)}) {
        hyprctl dispatch exec ($gtk | default "") ($prog)
        sleep $delay
        hyprctl dispatch tagwindow -- +($tag) ($selector):($alt_id | default $prog)
    } else {
        let existing = ($clients | select workspace tags | where ($it.tags | length) > 0 | where $it.tags.0 has $tag)
        let active_workspace = (hyprctl activeworkspace -j | from json | $in.id)

        if not ($existing | is-empty) {

            if ($existing.workspace.id.0 == $active_workspace) {
                hyprctl dispatch movetoworkspacesilent 3,tag:($tag)
            } else {
                hyprctl dispatch movetoworkspace ($active_workspace),tag:($tag)
            }
        }
    }
}

def main [arg: string] {

    match $arg {
        foot => {spawnrecall foot terminal 0.5sec class},
        firefox => {spawnrecall firefox browser 2sec class},
        cardamom-chai => {spawnrecall cardamom-chai todo 1sec title gtk-launch},
        chatgpt => {spawnrecall ChatGPT chat 2sec class gtk-launch FFPWA-01K5Q4VEZ5A8CYEEHRPJ9P9K6P},
    }
}
