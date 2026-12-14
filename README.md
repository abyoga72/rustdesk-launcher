# Andrew's RustDesk Remote Support Launcher

`start-support.cmd` is a Windows launcher used by clients of
[AB Computer Solutions](https://abcomputersolutions.com) to start a
remote support session with Andrew.

It asks for a support password, downloads the RustDesk configuration,
downloads the latest RustDesk, and starts it. RustDesk is not
permanently installed. After the session, RustDesk stays saved in
`%LOCALAPPDATA%\AndrewRustDesk` and only runs when the client starts it.
However, if the client installs RustDesk from inside the program, it
runs all the time as a Windows service and could allow remote access
whenever the computer is on. The launcher tells clients not to install
it unless Andrew asks.

**Download the latest version:**
https://github.com/abyoga72/rustdesk-launcher/releases/latest/download/start-support.cmd
