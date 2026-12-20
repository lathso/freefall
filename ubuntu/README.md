# Freefall on an old Ubuntu laptop

A light setup layer on top of upstream [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) (MIT). The upstream code is unchanged; this folder adds an installer, a launcher tuned for low-spec machines, and voice (push-to-talk or hands-free with a wake word, plus spoken replies).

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

First run, once: read where your screen goes and accept.

```bash
freefall-lite --mode guide --text "hello"
```

## Use

```bash
freefall-lite --mode guide --text "how do I change the wallpaper?"     # explains and points, never acts
freefall-lite --mode dry-run --text "open the file manager"            # shows what it would do
freefall-lite --mode background --private gedit --text "type hello"   # acts inside one app you name

freefall-voice                                  # push-to-talk: Enter = talk, Enter = stop, confirm the transcript
freefall-voice --hands-free                     # always listening, like a smart speaker
freefall-voice --hands-free --mode background --private gedit
```

### Hands-free

Say **"Freefall, how do I open settings?"** in one breath, or say just **"Freefall"**: it answers "Yes?" and waits for the request. The reply is read aloud with `espeak-ng` and also printed. Ctrl+C stops.

How it works: a small local detector (no packages) finds each spoken phrase; only those phrases go to cloud speech-to-text. A phrase without the wake word is dropped right after transcription. Hands-free refuses to start until you have accepted the first-run consent above.

Settings (in `~/.config/freefall/env`, all optional): `FREEFALL_WAKE_WORD` (default `freefall`), `FREEFALL_MIC_THRESHOLD` (raise it in a noisy room, try 800), `FREEFALL_TTS_VOICE` (an espeak-ng voice such as `en-us`), `FREEFALL_STT_LANGUAGE` (language hint for the request after the wake word, e.g. `te`), `FREEFALL_TASK_SECONDS` (default 60). `--quiet` turns spoken replies off.

## Why it is built this way

- A cloud model plans and cloud speech-to-text transcribes, so the laptop does no heavy work. Local vision models and on-device speech models are too slow on old hardware.
- Upstream's Linux client is text-only; `freefall-voice` adds the microphone and the voice.
- Keys live in `~/.config/freefall/env`, which `freefall-lite` refuses to read unless it is private (mode 600).

## Limits

- x86_64 Ubuntu/Debian only. Upstream marks Linux as a **preview**: expect rough edges.
- The headless Linux client does not offer Drive mode (real mouse and keyboard). Acting needs `--mode background --private APP` (works through accessibility, so only in apps that expose it). Whole-desktop control is not available from this client.
- The wake word is found in the cloud transcript, not by a local wake-word model: in hands-free, everything you say out loud near the microphone is sent for transcription, then dropped if the wake word is missing. Use push-to-talk when that is not acceptable. Each phrase is one API call, which may cost money.
- Wake-word detection works best in English; speech-to-text may spell the wake word differently ("free fall" is accepted).
- A reply is spoken after the task ends, not while it runs, and you cannot interrupt it by talking.
- The headless client denies every confirmation: sends, deletes and payments are never done by voice.
- Wayland shows a screen-share dialog; X11 does not.
- Your screen goes to the model provider you choose while a request runs.
- Not yet tested on real hardware by the author of this folder. If the installer or client fails, run `~/.local/share/freefall/app/squashfs-root/AppRun client --help` and read the message.

## Remove

```bash
rm -rf ~/.local/share/freefall ~/.local/bin/freefall-lite ~/.local/bin/freefall-voice ~/.config/freefall ~/.freefall
```
