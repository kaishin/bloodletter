# Bloodletter for Mac

![A lesson about copying values, with its text on the left and an exercise in the code editor on the right](docs/app.png)

Learn to write [Blood](https://github.com/anomalyco/blood) in a native Mac app that is itself written in Blood. Its window is drawn by Blood's own `ui` package, without a web view. It brings the real compiler, needs no account and never uses the network.

> [!NOTE]
> This is an unofficial fork of [Bloodletter](https://github.com/aewing/bloodletter). The course, the manual, and the original website and Linux app come from there. The native Mac app is made here. Neither project is made by the makers of Blood.

## Build it

You need a Mac with Apple silicon and macOS 15 or later, Apple's command line tools (`xcode-select --install`) and [Node](https://nodejs.org), which only the build uses.

```bash
git clone https://github.com/kaishin/bloodletter.git
cd bloodletter
tools/setup.sh          # installs the Blood version that this needs in ~/.blood
tools/package-gui.sh    # makes out/native/Bloodletter.app
open out/native/Bloodletter.app
```

To keep the app, move it to your Applications folder. It needs nothing else from this folder.

### Or download it

There is also [a finished build](https://github.com/kaishin/bloodletter/releases/latest). Apple hasn't checked it, so macOS blocks it the first time. To allow it, try to open the app once, then go to System Settings, Privacy & Security, and choose Open Anyway. If you'd rather not, build it yourself.

## What you get

- **A course.** 63 short lessons in twelve subjects, from functions and loops to packages, concurrency, files and JSON, with 84 exercises. Each lesson explains one thing with a short example, names the compiler errors you may see and links to the manual.
- **The real compiler.** Blood itself checks your code and runs the tests. The app brings its own copy, so there is nothing to install.
- **A manual.** It covers the standard library with examples, your own programs, and Blood's own guides. One search finds lessons and pages.
- **A memory.** Solving something alone counts for more than solving it with help, and lessons come back for review just before you'd forget them.

Blood is early: its makers call it pre-alpha and advise against using it in production. So is this app.

## What the original has

The [original website and Linux app](https://github.com/aewing/bloodletter) also have an optional AI tutor, which the native app leaves out. Their code is in this repository too, so that the lessons can stay the same. For the website or Linux, use the original.

## Your data

Your progress stays on your Mac, in a folder that Settings shows. Your code is checked there too. There is no account and no tracking.

Exercises can't use files, the network or C code, and they are stopped if they run too long. That limits accidents, but it isn't a security sandbox.

## Working on it

[DESIGN.md](DESIGN.md) explains how it fits together. [AGENTS.md](AGENTS.md) has the setup and conventions.

The native app is in `pkg/gui`.

## License

[MIT](LICENSE), like the original. Blood is also under the MIT license, and the app includes its compiler. The fonts are under the SIL Open Font License. The file `Contents/Resources/licenses.txt` in the app has the licenses of everything that it includes.
