#!/usr/bin/env nu

def spawnrecall [prog: string, window_id: string, selector:string, tag: string, delay: duration, gtk:bool = false] {
    let clients = (hyprctl clients -j | from json)

    if ($clients | select ($selector) | all {($in | get ($selector)) != ($window_id)}) {
        hyprctl dispatch exec ( if $gtk { "gtk-launch" } else {""} ) ($prog)
        sleep $delay
        hyprctl dispatch tagwindow -- +($tag) ($selector):($window_id)
    } else {
        let existing = ($clients | select workspace tags | where ($it.tags | length) > 0 | where $it.tags.0 has $tag)
        let active_workspace = (hyprctl activeworkspace -j | from json | $in.id)

        if ($existing | is-not-empty) {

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
        foot => {spawnrecall "foot tmux" foot class terminal 0.5sec},
        firefox => {spawnrecall firefox firefox class browser 2sec},
        cardamom-chai => {spawnrecall cardamom-chai cardamom-chai title todo 1sec true},
        chatgpt => {spawnrecall ChatGPT FFPWA-01K5Q4VEZ5A8CYEEHRPJ9P9K6P class chat 2sec true},
    }
}
