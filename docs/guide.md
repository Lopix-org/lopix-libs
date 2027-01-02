# Build a list editor

Start with the [starter project](../examples/starter/) to get a working
window with a small data model, a menu and a test that simulates user input.
You can exercise the entire add, remove and undo sequence before opening a
window on your own display.

## Run a copy

Follow the [build prerequisites](../README.md) and install Git, GNU tar
and `desktop-file-validate`. Use a full Git checkout of the library. From
its root, choose a new destination beside the repository.

```sh
export LOPIX_LIBS_REPO="$PWD"
cp -R examples/starter ../my-list
cd ../my-list
make quick
make picture
```

Expect `PASS starter`. Open `build/window.png` to see three entries with
the second selected. The test uses a temporary home. On an X11 desktop,
run `make run` to use the app with your own settings. Type an entry,
press Enter, select the row, press Delete and choose **Undo**.

The build reads `lopix.lock` and extracts the selected revision from
`LOPIX_LIBS_REPO`. If Git reports an unknown object, check that your local
repository has the history containing that revision. Editing the library
working tree leaves the extracted copy unchanged.

## Make it yours

1. In [about.fsc](../examples/starter/src/about.fsc), change `NAME`,
   `PROGRAM` and `ID`. Choose a stable reverse-domain ID you control.
   Replace `data/icon.svg`. Run `make` to build and validate the desktop entry.
2. Change the list rules in [entries.fsc](../examples/starter/src/entries.fsc)
   and update [the test](../examples/starter/tests/run.fsc) at the same time.
   Keep file operations in [store.fsc](../examples/starter/src/store.fsc).
3. Open [main.fsc](../examples/starter/src/main.fsc). The `Model` holds
   state between frames. The `view` function lays out controls using that
   state. The `act` function receives actions, changes the model and saves
   edits. Keep each control's ID stable across redraws.

Use `w.area` for layout. The kit limits each backing pixmap to 16,777,216
pixels and each edge to 32,767 pixels. If a resize exceeds those limits or
the server cannot allocate a replacement, the window keeps drawing into
the part of its previous picture that still fits at the upper left. The next
size that fits restores the full view. Only accepted sizes are remembered.

When using `lopix.draw.backing` directly, a rejected size or failed pixmap
allocation leaves the previous backing owned by the caller. Keep using it
at its original size or release it with `backing_close`.

Questions opened with `kit.ask` stay centered in the drawable area as the
window moves or changes size. If the window becomes too small for the full
question, Escape still cancels it. Lower-level dialogs in separate windows
keep their supplied trigger and work area on `reflow_dialog`. Use
`reflow_dialog_at` with `inside` set to true for a dialog drawn in its owner.

## Reject duplicate names

The [Plants example](../tests/app/guide.fsc) demonstrates a stricter
entry field. These excerpts belong to that program. Its model keeps the
field state in `m.name`, and `known` compares the typed text with the list.

```ficsh
fn name_row(w: *kit.Window, form: *Box, m: *Model) {
    var error: *const u8
    if known(m) { error = "There is a plant with this name" }
    let box = kit.row(w,form,"Name")
    kit.field_as(w,box,FieldSpec { key:kit.key(Id.Name,1),name:"Name",error:error },&m.name)
}
```

The field shows the error and blocks Enter while the name is a duplicate.
A separate **Add** button can also request an insertion. Keep the final
checks in `add` so they apply to every route.

```ficsh
let t = typed(m)
if m.count == 8 || t.len == 0 || t.len > 63 || known(m) { return }
```

In the action handler, the field submits through `Submit`. The adjacent
watering control sends `Change` with the selected value.

```ficsh
kit.ActionKind.Submit => { add(m) }
kit.ActionKind.Change => { if a.id == Id.Water { m.water = a.value } }
```

The test enters the same name a second time and checks both the event
result and the number of rows. Use this pattern in your copied project's
`tests/run.fsc`, adapting the field ID and model to your app.

```ficsh
trial.write(w,Id.Name,"Fern"[..])
check(!trial.submit(w,false) && m.count == 1,"twice the same name")
```

Run `make quick` again after each change. If you add a saved setting,
also check it after reopening the window, as the starter does for sort order.

## Use the installed package

The `lopix-libs` package holds this library on Arch Linux, CachyOS, Debian 13, Ubuntu 24.04 and 26.04,
Fedora 44 and 45, and OpenMandriva Rock and ROME.

```sh
curl -fsSL https://lopix.org/install.sh | sh -s -- libs
cp -R /usr/share/lopix-libs/examples/starter my-list
cd my-list
make LIBS=/usr/share/lopix-libs
```

In your own build, add `-I /usr/share/lopix-libs/src`. The library is source
that becomes part of your program, so in a package it is a build dependency,
such as `makedepends=(lopix-libs)` or `BuildRequires: lopix-libs`. Users of your app don't need it. The library is
still changing: before 1.0, a new minor version can need changes in your app.
To stay on one revision instead, keep a copy as described below.

## Use the library in an existing project

Add the library's `src` and the FicshScript standard library root to
the compiler search path. For example, from a directory with `main.fsc`,
with `FICSH_ROOT` and `LOPIX_LIBS_REPO` set and `ficshc` on your path, run

```sh
ficshc -I "$LOPIX_LIBS_REPO/src" -I "$FICSH_ROOT" -O2 --memory=fast main.fsc -o my-app
```

This command uses the checked-out sources directly. For repeatable builds,
record a tested revision and follow the [starter Makefile](../examples/starter/Makefile)
to extract it. Match the [runtime libraries](../manifest.toml) to the
modules your app imports and distribute the library's [license](../LICENSE)
and [notice](../NOTICE) with your package.

## Show a card that goes by itself

A card tells something without asking for anything: it takes neither the
keyboard nor the pointer. In an action, call `kit.open_card(w, id, 6000)`.
The last number is its time in milliseconds. In the view function, after
the control it hangs from, place its contents.

```ficsh
fn watered(w: *kit.Window) {
    let at = panels.PanelAt { id:Tend.Watered,name:"The fern has water",at:Tend.Open,width:220,height:64 }
    var room: Box
    if !kit.hanging_card(w,&at,&room) { return }
    kit.button(w,Tend.Undo,Box { x:room.x+14,y:room.y+15,w:90,h:34 },PushButton { name:"Undo" },null)
    kit.end_card(w)
}
```

A screen reader says the name of the card once. The card stays while the
pointer or the keyboard is on it, and at least two seconds after they left.
Tab reaches it right after its control, and Escape on it closes it. A
window has one card: opening another replaces it and begins the time anew.
A panel, menu or question at the same control takes its place.

A button in the card does not close it. Call `kit.close_card(w)` for that.
`kit.card_open(w, id)` says whether the card is still there. With `guard`
in `PanelAt` it takes no press in its first half second.
The [browser example](../examples/browse.fsc) has one below its downloads.

## Ask for a day or a time

`kit.date_picker(w, id, box, &spec, &state)` places a calendar, usually in
a hanging panel. `DateSpec` in [calendar.fsc](../src/lopix/ui/calendar.fsc)
has the kind: a day, a day with a time, a time, a month or a week. It also
has the least and the most value, and the day and time of now, since the
control never looks at a clock. `kit.date_picker_size(w, &spec)` is the
room it needs.

Keep a `DateState` in your model. `state.at` holds the year, month, day,
hour, minute and second, and `state.set` says whether anything is chosen.
`Change` comes with every change and `Submit` when the person is done, so
close the panel on `Submit`. A typed time may lie outside of the limits:
ask `kit.date_fits(&spec, &state)` before you use it. Give the keyboard to
the calendar by its ID. See `arrival_panel` in the
[browser example](../examples/browse.fsc).

## Show an address and edit it in place

An address bar draws its text while nobody types and turns into a field where it is
pressed. `examples/address.fsc` is a whole program that does it. The field gets three
things beyond a usual one:

```ficsh
kit.field_as(w,box,FieldSpec { key:kit.key(Id.Address,1),name:"Address",unseen:8,first_all:true },&b.address)
```

- `unseen` is a number of bytes at the start, here those of `https://`. They lie out of
  sight when the field appears or gets a new value, and come into sight when the cursor
  goes there. Copying and the screen reader always have the whole text. Such a field runs
  from left to right in every window. Set `ltr` for an address without a hidden start.
- `first_all` selects everything with the click that gives the field the keyboard. A drag
  keeps what it chose.
- `kit.hand_press(w,Id.Address,e)`, called when the drawn area hears `Down`, gives that
  press to the field of the next picture, with its moves and its release.

For a field that gets the keyboard from a shortcut, `kit.select_all(&b.address)` selects
everything and leaves the beginning in sight.

In `Context`, `kit.extend_menu_after(w,EditCommand.Paste,items)` puts items below the field's own
Paste. `kit.paste_reason(w)` says why there is nothing to paste, or is null. Ask for `Context`
with `context:true` in the field's specification.

## Draw a floating panel over a page

Call `kit.floating_panel(w, id, name, box)` from the window's view function.
Use a stable ID and logical window coordinates. If it returns true, place
the controls and call `kit.end_float(w)`. Clicks outside the panel reach
the underlying controls. The panel stays open while you keep placing it.

For a highlight that lets clicks through, use `kit.overlay(w, id, box)`
with drawing calls only. Pair a successful call with `kit.end_overlay(w)`.
The window owns the drawing layers and releases them when the sheets
disappear. The [panel test](../tests/panels/run.fsc) shows both together.
