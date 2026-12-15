#!/bin/sh

# The ImageMagick conversion tool doesn't seem to always generate
# ICO files with background transparency properly. Please validate
# that the output has a transparent background.

convert ../app/res/velvet-moon.png -define icon:auto-resize ../app/moonlight.ico
convert ../app/res/velvet-moon.png -resize 64x64 ../app/moonlight_wix.png

echo IMPORTANT: Validate the icon has a transparent background before committing!
