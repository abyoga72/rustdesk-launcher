# Andrew's RustDesk Remote Support Launcher

`start-support.cmd` is a Windows launcher used by clients of
[AB Computer Solutions](https://abcomputersolutions.com) to start a
remote support session with Andrew.

It asks for a support password, downloads the RustDesk configuration,
downloads the latest RustDesk, and starts it. RustDesk is not
permanently installed. After the session, RustDesk stays saved in
`%LOCALAPPDATA%\AndrewRustDesk` and only runs when the client starts it.

**Download the latest version:**
https://github.com/abyoga72/rustdesk-launcher/releases/latest/download/start-support.cmd
