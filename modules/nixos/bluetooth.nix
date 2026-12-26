{...}: {
  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  boot.extraModprobeConfig = "options btusb enable_autosuspend=0";

  services.blueman.enable = true;
}
