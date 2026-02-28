#!/bin/bash

# Restores the shader after screenhot has been taken
restore_shader() {
	if [ -n "$shader" ]; then
		hyprshade on "$shader"
	fi
}

# Saves the current shader and turns it off
save_shader() {
	shader=$(hyprshade current)
	hyprshade off
	trap restore_shader EXIT
}

save_shader # Saving the current shader

if [ -z "$XDG_PICTURES_DIR" ]; then
	XDG_PICTURES_DIR="$HOME/Pictures"
fi

scrDir=$(dirname "$(realpath "$0")")
source $scrDir/globalcontrol.sh
swpy_dir="${confDir}/swappy"
save_dir="$XDG_PICTURES_DIR/Screenshots/$(date +%Y-%m-%d)"
save_file=$(date +'%y%m%d_%Hh%Mm%Ss_screenshot.png')
#temp_screenshot="/tmp/screenshot.png"
save_path="${save_dir}/${save_file}"


mkdir -p "$save_dir"
mkdir -p "$swpy_dir"
echo -e "[Default]\nsave_dir=$save_dir\nsave_filename_format=$save_file" >$swpy_dir/config

function print_error
{
	cat <<"EOF"
    ./screenshot.sh <action>
    ...valid actions are...
        p  : print all screens
        s  : snip current screen
        sf : snip current screen (frozen)
        m  : print focused monitor
EOF
}

case $1 in
p) # print all outputs
        grimblast copysave screen "$save_path" ;;
s) # drag to manually snip an area
        grimblast copysave area "$save_path" ;;
sf) # frozen screen
        grimblast --freeze copysave area "$save_path" ;;
m) # print focused monitor
        grimblast copysave output "$save_path" ;;
*) 
        print_error ;;
esac


#rm "$temp_screenshot"

if [ -f "$save_path" ]; then
	notify-send -a "t1" -i "$save_path" "saved in ${save_dir}"
fi

#grimblast --notify copy save area "$save_path"
