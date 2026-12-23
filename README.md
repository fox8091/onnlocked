# Onnlocked

## ⚠️ Warning! ⚠️
Your warranty will likely be void as a result of running this exploit.

The author claims no responsibility for damaged or bricked devices, relationship issues due to the living room TV being "unavailable for research", etc.


## About

Onnlocked is a OP-TEE exploit that allows unlocking the bootloader on most Amlogic-based Android devices. This exploit runs from ADB shell on most devices, though some may need to be rooted with a temporary root exploit first. The exploit binary has checks to ensure that `/dev/tee0` is actually usable, that the device is actually running OP-TEE, and that authentication to the TA actually works before issuing any commands, and only runs officially documented commands. As such, the risk of damaging a device is quite low, but do ensure that you have a recovery method before flashing anything after the unlock.

## Usage

Extract the release ZIP, push the binary to the device over ADB using `adb push onnlocked /data/local/tmp/`, then run the unlock with `adb shell -t "chmod 755 /data/local/tmp/onnlocked; /data/local/tmp/onnlocked"`. Once the device says it's unlocked, a reboot will put you into recovery mode, requiring a factory reset.

## Explanation

This exploit relies on a trio of oversights in the OP-TEE AVB trustlet implementation. Specifically,

1. `/dev/tee0` is accessible for the `shell` user. This allows interacting directly with OP-TEE from an ADB shell, with the required ioctls and UUIDs documented by OP-TEE. Thanks to temporary root exploits capable of disabling SELinux, this isn't a hard requirement.
1. AVB TA allows public login. Public login is a "feature" that TAs can use to allow unauthenticated communication from the non-secure world.
1. [AVB TA doesn't lock state after exiting the bootloader](https://github.com/OP-TEE/optee_os/commit/3912fa9e6afec5270628f2e159f8acd87add8c80). This one is the real oversight, as it means that anyone capable of speaking to the AVB TA is able to modify the lock state, the rollback indexes, and the persistent values stored by AVB.

## Tested devices

- Onn 4K Plus (coffey): Working, unpatched as of 2026-12-22
- Onn 4K Pro (jarvis2): Working, unpatched as of 2026-12-23
- Google TV Streamer (kirkwood): **NOT working**, Google's AVB TA implementation doesn't allow public login.

## Building

Fair warning here, the build script is only intended for use on Linux, only targets armv7a, and would require modification to work under Windows directly. However, it does work under WSL. This has only been tested with the [r27d release](https://github.com/android/ndk/wiki/Changelog-r27) of the NDK, however any version with an API 30 Clang compiler should work, and other API versions likely work as well.

Assuming you're running a supported setup or have made those changes, building should be as simple as exporting `ANDROID_NDK_HOME` and running `make`.
