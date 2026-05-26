# kitty-brightbold (The "Foresaken" Edition)

This repo exists because I was radicalised by $${\color{darkblue}trying\ to\ read\ blue\ text\ on\ a\ black\ background}$$

The maintainer of the upstream Kitty project has deemed it unconscionable to include a simple, *optional* configuration argument `bold_is_bright`, a change which would make Kitty actually behave as many applications expect and has no downside...

Unfortunately, it seems that Kovid Goyal's feelings towards the users of Kitty lie somewhere between indifference and contempt, and the Kitty project exists purely as a vehicle for his ego and self-edification. Sad!

## `bold_is_bright.patch`

Enables Kitty to render colours as bright when ANSI bold is enabled, like just about every other terminal emulator since time immemorial

## `build_kitty.sh`

It applies the highly dangerous and forbidden `bold_is_bright` patch on top of the pristine upstream source, builds it, and copies the resulting executables here to use as you wish.


    ./build_kitty.sh

By default, it will fetch the stable `v0.47.0` tag. This is the only version that is guaranteed to work, but If you prefer to live on the edge with the absolute latest upstream code:

    ./build_kitty.sh --latest

Once the script finishes compiling and copying, you will find your custom `kitty` and `kitten` binaries right in this directory.

Don't forget to add this to your `~/.config/kitty/kitty.conf`:

     bold_is_bright true
