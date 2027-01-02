# Lopix Libraries changes

## 0.3.0

`kit.open_card` and `kit.hanging_card` hang a card from a control. It tells something, never takes the keyboard and goes by itself. `kit.date_picker` asks for a day, a time, a month or a week. The [guide](docs/guide.md#show-a-card-that-goes-by-itself) explains both.

`FieldSpec.unseen`, `ltr` and `first_all` and `kit.hand_press` are for an address that is drawn until somebody presses it, as in [examples/address.fsc](examples/address.fsc). In every text field a drag after a double click now selects whole words.

`kit.open_small` opens a small window above all others for a surface, such as a video that goes on beside other work. [examples/player.fsc](examples/player.fsc) shows it.

`kit.hold_pointer` holds the pointer for a surface, as games and maps want it, and `kit.stage_pointer_picture` gives it a picture as pointer. A program that does anything before `kit.run` calls `kit.picture_helper` first of all, also for the held pointer.

`SideRow.uses` shows at a tab that its page shares the screen, or uses the camera or the microphone, and at a closed folder that a tab in it shares the screen. A new icon, `ShareScreen`, goes with it.

## 0.2.1

There are now packages for Debian 13, Ubuntu 24.04 and 26.04, Fedora 44 and 45, and OpenMandriva Rock and ROME, next to Arch Linux and CachyOS.

## 0.2.0

The library is available as a package, `lopix-libs`. See [Use the installed package](docs/guide.md#use-the-installed-package).

Shared X11, drawing, accessibility, file and application modules are distributed as FicshScript source.

The [application guide](docs/guide.md) shows how to build the starter and pin a library revision.
