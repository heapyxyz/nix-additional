# `ryzenadj`

This repo provides a NixOS module for applying [RyzenAdj](https://github.com/FlyGoat/RyzenAdj) power limit profiles on AMD Ryzen laptops. It applies one profile on AC power and another on battery and reapplies them after suspend/resume.

It enables the `ryzen_smu` kernel driver and installs `ryzenadj` so you can inspect the current limits with `sudo ryzenadj -i`.

## Add the module

Add this repo as a flake input:

```nix
{
  inputs.nix-additional.url = "github:heapyxyz/nix-additional";
}
```

Then enable the module in your NixOS configuration:

```nix
{ inputs, ... }:

{
  imports = [ inputs.nix-additional.nixosModules.ryzenadj ];

  services.ryzenadj.enable = true;
}
```

The defaults are balanced profiles for a 15 W Ryzen laptop:

- 18 W fast / 12 W slow on battery
- 25 W fast / 15 W slow on AC

Check the stock values with `sudo ryzenadj -i` before tuning.

## Options

| Option                  | Default | Meaning                                                               |
| ----------------------- | ------- | --------------------------------------------------------------------- |
| `enable`                | `false` | Enable the RyzenAdj profiles service.                                 |
| `ac.fastLimit`          | `25000` | AC PPT fast limit in milliwatts (`--fast-limit`).                     |
| `ac.slowLimit`          | `15000` | AC PPT slow limit in milliwatts (`--slow-limit`).                     |
| `ac.tctlTemp`           | `90`    | AC Tctl temperature limit in °C (`--tctl-temp`).                      |
| `ac.apuSkinTemp`        | `48`    | AC APU skin temperature limit in °C (`--apu-skin-temp`).              |
| `ac.skinTempLimit`      | `null`  | AC power limit in mW above the skin temperature limit (`null` = off). |
| `battery.fastLimit`     | `18000` | Battery PPT fast limit in milliwatts.                                 |
| `battery.slowLimit`     | `12000` | Battery PPT slow limit in milliwatts.                                 |
| `battery.tctlTemp`      | `85`    | Battery Tctl temperature limit in Celsius.                            |
| `battery.apuSkinTemp`   | `45`    | Battery APU skin temperature limit in Celsius.                        |
| `battery.skinTempLimit` | `10000` | Battery power limit in mW above the skin temperature limit.           |

`slowLimit` must not exceed `fastLimit` and `skinTempLimit` must not exceed `slowLimit`.
