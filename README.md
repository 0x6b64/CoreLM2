# CoreLM

C++20 project built with CMake (Ninja) and Clang inside a Docker container.
You don't need a compiler, CMake, or other tools on your machine. Docker and Git are all you need.

Want to contribute? Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## Contents

1. [Install Docker](#1-install-docker)
2. [Install Git](#2-install-git)
3. [Get the code](#3-get-the-code)
4. [Build and run](#4-build-and-run)
5. [Everyday workflow](#5-everyday-workflow)
6. [VS Code (optional)](#6-vs-code-optional)
7. [Troubleshooting](#7-troubleshooting)

Commands go in a terminal: **Terminal** on macOS and Linux, or the **Ubuntu (WSL)** terminal on Windows.
Copy each block and run it as is.

---

## 1. Install Docker

You need **Docker** with the **Compose v2** plugin. That's the `docker compose` command, with a space. The old `docker-compose` has a hyphen and won't work.

Choose your operating system:

### Ubuntu Linux

> **Important:** do not use the Snap version of Docker (`snap install docker`), and don't use the Docker
> from Ubuntu Software. Snap Docker can only see files in your home folder, so the project won't work with it.

**Step 1: Remove any old or Snap versions of Docker.** If nothing is installed, these commands just print "not installed" messages, which is fine.

> ⚠️ `--purge` also deletes any images, containers and volumes the Snap version of Docker has stored.

```sh
sudo snap remove --purge docker
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do sudo apt-get remove -y $pkg; done
```

**Step 2: Add Docker's package repository and install Docker.**

Run the whole block - but one command at a time. DO NOT COPY PASTE the entire block into the shell. The first part tells apt where Docker's packages are. Without it, the install
command at the end fails with `Package 'docker-ce' has no installation candidate`.

```sh
# Add Docker's signing key
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add Docker's repository
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update

# Install Docker
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

During the second `apt-get update`, a line containing `download.docker.com/linux/ubuntu` should appear.
If it doesn't, check that the repository file exists:

```sh
cat /etc/apt/sources.list.d/docker.list
```

It should print one line starting with `deb [arch=...`. If the file is missing, run the block again.

**Step 3: Let your user run Docker without `sudo`.**

```sh
sudo usermod -aG docker $USER
```

Then **log out and log back in** (or restart) so the change takes effect.

**Step 4: Check that Docker works.**

```sh
sudo apt install util-linux-extra
newgrp docker

docker run --rm hello-world
docker compose version
```

The first command should print `Hello from Docker!`. The second should print `Docker Compose version v2.x.x`.

Also check that `docker` is the newly installed version and not a leftover Snap:

```sh
command -v docker
```

This should print `/usr/bin/docker`. If it prints `/snap/bin/docker`, run `sudo snap remove --purge docker`
(Step 1), then open a new terminal.

> Other Linux distributions (Debian, Fedora, …): follow https://docs.docker.com/engine/install/,
> then do Steps 3 and 4 above.

### macOS

1. Download **Docker Desktop** from https://www.docker.com/products/docker-desktop/.
   Choose **Apple Silicon** for M1/M2/M3/M4 Macs or **Intel chip** for older Macs. If you're not sure,
   click  → **About This Mac** and look at "Chip".
2. Open the downloaded `.dmg` and drag **Docker** into **Applications**.
3. Open **Docker** from Applications and accept the terms. Wait until the whale icon in the menu bar
   stops animating. Docker is then running.
4. Check it in Terminal:

   ```sh
   docker run --rm hello-world
   docker compose version
   ```

Docker Desktop must be **running** whenever you work on the project.

### Windows 10/11

On Windows, the project runs inside **WSL 2**, a built-in Linux environment.

1. Open **PowerShell as Administrator**: right-click the Start button and choose **Terminal (Admin)**
   or **Windows PowerShell (Admin)**. Then run:

   ```powershell
   wsl --install
   ```

   Restart your computer when asked. After the restart, an **Ubuntu** window opens. Choose a Linux
   username and password there.
2. Download and install **Docker Desktop** from https://www.docker.com/products/docker-desktop/.
   Keep **"Use WSL 2 instead of Hyper-V"** checked during setup.
3. Open Docker Desktop and go to **Settings → Resources → WSL Integration**. Turn on **Ubuntu**, then
   click **Apply & restart**.
4. Open the **Ubuntu** app from the Start menu. Run **every command in the rest of this guide in this
   Ubuntu terminal**, not in PowerShell or Command Prompt. Check that Docker works:

   ```sh
   docker run --rm hello-world
   docker compose version
   ```

---

## 2. Install Git

Check whether Git is already installed:

```sh
git --version
```

If that prints a version number, go on to step 3. If not:

- **Ubuntu / WSL:** `sudo apt-get update && sudo apt-get install -y git`
- **macOS:** run `xcode-select --install` and click **Install** in the window that appears.

---

## 3. Get the code

Clone the repository into your home folder.

> **Windows users:** run this in the Ubuntu terminal. Keep the code inside Linux (`~/...`) and **not**
> under `/mnt/c/...`, which is much slower.

```sh
cd /workspace
git clone https://github.com/0x6b64/CoreLM.git
cd /workspace/CoreLM
```

**NOTE** If the repo is cloned a different location - update `Dockerfile` and `compose.yaml` accordingly.

If you already use SSH keys with GitHub, you can clone with
`git clone git@github.com:0x6b64/CoreLM.git` instead.

> If GitHub asks for a username and password, the repository is probably private. Ask the owner for
> access. Then sign in with a [personal access token](https://github.com/settings/tokens) as the
> password (your GitHub account password won't work), or use SSH.

From here on, **run every command from inside the `CoreLM` folder**.

---

## 4. Build and run

### The quick way

```sh
./run.sh
```

This one command does everything below. It creates `.env` (only when needed), reuses the dev
container if it already exists (starting it if it's stopped, and building it only when it's missing or
`.env` changed), configures (only the first time), builds, and runs `hello`. After editing the
`Dockerfile`, run `docker compose up -d --build` yourself to rebuild the container. You should see `Hello, World!` at the end.

```sh
./run.sh release              # optimized build
./run.sh debug -- arg1 arg2   # pass arguments to hello
```

### Step by step

If you'd rather run each step yourself:

**Step 1: Save your user ID (one time only).**
This makes files created by the container belong to you rather than to `root`.

```sh
echo "HOST_UID=$(id -u)" > .env
echo "HOST_GID=$(id -g)" >> .env
```

**Step 2: Build and start the development container.**
The first run downloads and installs the toolchain and takes a few minutes. Later runs are fast.

```sh
docker compose up -d --build
```

**Step 3: Configure, build, run, and test.**

```sh
docker compose exec dev cmake --preset debug
docker compose exec dev cmake --build --preset debug
docker compose exec dev ./build/debug/hello
docker compose exec dev ctest --preset debug
```

You should see:

```
Hello, World!
...
100% tests passed, 0 tests failed out of 2
```

**🎉 The project is set up and working.**

---

## 5. Everyday workflow

Edit the code on your machine with any editor. The project folder is shared with the container, so
your changes show up there right away.

| Task                                   | Command                                                                           |
| -------------------------------------- | --------------------------------------------------------------------------------- |
| Build and run (all in one)             | `./run.sh` (or `./run.sh release`)                                                |
| Start the container                    | `docker compose up -d`                                                            |
| Build                                  | `docker compose exec dev cmake --build --preset debug`                            |
| Run the program                        | `docker compose exec dev ./build/debug/hello`                                     |
| Run tests                              | `docker compose exec dev ctest --preset debug`                                    |
| Open a shell inside the container      | `docker compose exec dev bash`                                                    |
| Format the code                        | `docker compose exec dev bash -c 'clang-format -i src/*.cpp include/corelm/*.hpp tests/*.cpp'` |
| Stop the container                     | `docker compose down`                                                             |
| Rebuild after changing the `Dockerfile` | `docker compose up -d --build`                                                   |

For an optimized build, use `release` in place of `debug`: for example,
`cmake --preset release`, `cmake --build --preset release`, then `./build/release/hello`.

When you open a shell in the container, you can run the commands without the `docker compose exec dev` prefix:

```sh
docker compose exec dev bash
cmake --build --preset debug && ./build/debug/hello
exit
```

### Project layout

```
include/corelm/   public headers
src/              library sources and the `hello` executable
tests/            GoogleTest unit tests (downloaded automatically by CMake)
docs/design/      design documents for non-trivial changes
docs/ai-logs/     prompts/conversations behind AI-generated changes
Dockerfile        the build environment (Ubuntu 24.04, Clang, CMake, Ninja)
compose.yaml      starts the development container
```

---

## 6. VS Code (optional)

1. Install [VS Code](https://code.visualstudio.com/) and the
   **Dev Containers** extension (`ms-vscode-remote.remote-containers`).
   Windows users should also install the **WSL** extension, then open the
   project from the Ubuntu terminal with `code ~/CoreLM`.
2. Do step 1 of [Build and run](#4-build-and-run) (the `.env` file) if you haven't already.
3. Open the `CoreLM` folder in VS Code.
4. Open the command palette (**Ctrl+Shift+P**, or **Cmd+Shift+P** on macOS) and run
   **Dev Containers: Reopen in Container**.

VS Code now runs inside the container, with clangd (code completion) and CMake Tools installed.
Pick the `debug` preset when CMake Tools asks.

---

## 7. Troubleshooting

| Problem | Fix |
| ------- | --- |
| `permission denied while trying to connect to the Docker daemon socket` (or `... to the docker API at unix:///var/run/docker.sock`) | Linux: your login session doesn't have the `docker` group yet. Check `id`: if `docker` isn't listed, log out of your desktop session completely and log back in, or restart. Closing the terminal isn't enough. For a quick fix in one terminal, run `newgrp docker`. If `id` still doesn't list `docker` after logging back in, run Step 3 of [Ubuntu Linux](#ubuntu-linux) again. |
| `Cannot connect to the Docker daemon` | macOS/Windows: open Docker Desktop and wait until it says it's running. Linux: `sudo systemctl start docker`. |
| `no configuration file provided: not found` | You're not in the `CoreLM` folder: run `cd ~/CoreLM`. On Linux this also happens with **Snap Docker**; see [Ubuntu Linux](#ubuntu-linux). |
| `Package 'docker-ce' has no installation candidate` or `Unable to locate package containerd.io` | Docker's repository wasn't added. Run the whole block in [Ubuntu Linux](#ubuntu-linux), Step 2, including the lines before the install command. |
| `docker: 'compose' is not a docker command` | The Compose plugin is missing. Ubuntu: `sudo apt-get install -y docker-compose-plugin`. Desktop: update Docker Desktop. |
| `service "dev" is not running` | Start it with `docker compose up -d`. |
| CMake fails while downloading `googletest` | The first configure needs internet access. Check your connection or proxy and run it again. |
| Files in `build/` are owned by `root` | You skipped the `.env` step. Run `docker compose down`, `sudo rm -rf build`, create `.env` (see [Build and run](#4-build-and-run)), then `docker compose up -d --build`. |
| Something is in a strange state | Start fresh: `docker compose down`, `rm -rf build`, `docker compose up -d --build`, and repeat step 3 of [Build and run](#4-build-and-run). |
