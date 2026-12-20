# Freefall on an old Ubuntu laptop

A light setup layer on top of upstream [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) (MIT). The upstream code is unchanged; this folder adds an installer, a launcher tuned for low-spec machines, and push-to-talk voice.

## Install

```bash
sudo apt-get update && sudo apt-get install -y git
git clone --depth 1 https://github.com/lathso/freefall
sh freefall/ubuntu/install.sh
```

The installer asks for sudo once (apt packages), downloads the **official** Linux release, checks its SHA-256 and stops if it does not match, unpacks it (no FUSE needed) and installs `freefall-lite` and `freefall-voice` into `~/.local/bin`.

Then put your keys in the private file it created:

```bash
nano ~/.config/freefall/env     # GEMINI_API_KEY for planning; GROQ_API_KEY or OPENAI_API_KEY for voice
```

## Use

```bash
freefall-lite --mode guide --text "how do I change the wallpaper?"     # explains and points, never acts
freefall-lite --mode dry-run --text "open the file manager"            # shows what it would do
freefall-lite --mode background --private gedit --text "type hello"   # acts inside one app you name

freefall-voice                                  # Enter = talk, Enter = stop, confirm the transcript
freefall-voice --mode background --private gedit
freefall-voice --language te                    # speech language hint (ISO 639-1)
```

The first run names which services receive your screen and waits for you to agree. Esc twice stops everything.

## Why it is built this way

- A cloud model plans and cloud speech-to-text transcribes, so the laptop does no heavy work. Local vision models and on-device speech models are too slow on old hardware.
- Upstream's Linux client is text-only; `freefall-voice` adds a microphone. It shows you the transcript and waits for your OK before anything runs.
- Keys live in `~/.config/freefall/env`, which `freefall-lite` refuses to read unless it is private (mode 600).

## Limits

- x86_64 Ubuntu/Debian only. Upstream marks Linux as a **preview**: expect rough edges.
- The headless Linux client does not offer Drive mode (real mouse and keyboard). Acting needs `--mode background --private APP` (works through accessibility, so only in apps that expose it). Whole-desktop control is not available from this client.
- Wayland shows a screen-share dialog; X11 does not.
- Your screen goes to the model provider you choose while it runs. Use guide or dry-run to look before acting.
- Not yet tested on real hardware by the author of this folder. If the installer or client fails, run `~/.local/share/freefall/app/squashfs-root/AppRun client --help` and read the message.

## Remove

```bash
rm -rf ~/.local/share/freefall ~/.local/bin/freefall-lite ~/.local/bin/freefall-voice ~/.config/freefall ~/.freefall
```
