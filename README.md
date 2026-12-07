# hutao-kernel-thyme

Build repo for **Xiaomi 10S (thyme)** kernel `4.19.325-cip326-hutao-perf`.

- Base: https://github.com/bcggxx/android_kernel_xiaomi_sm8250 (4.19.325)
- Root: **SukiSU Nova** kernel-side (builtin branch, v3.0.0-r1, manager `com.sukisu.nova`)
- **SUSFS v2.4.0** backport: sus_path UID filter + priority UID filter (getpriority/setpriority/ioprio hooks), CTIME spoof fix
- Local version: `-cip326-hutao-perf`, `CONFIG_LOCALVERSION_AUTO` off

Trigger: push an updated `susfs-2.4-nova.diff` to `main`, or run the workflow manually.
Each run publishes a release with `build.log` and (on success) the AK3 zip
`HutaoKernel_thyme_MIUI_4.19.325-cip326-hutao-perf.zip`.

Flashing: TWRP / AK3 in kernel managers, device `thyme`, MIUI/HyperOS. Back up boot first.
