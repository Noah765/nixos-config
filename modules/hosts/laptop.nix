{
  lib,
  inputs,
  ...
}: {
  hosts.laptop.settings = {
    imports = [inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t490];

    core = {
      bluetooth.enable = true;
      impermanence.disk = "nvme-WDC_PC_SN730_SDBQNTY-256G-1001_194232806415";
      impermanence.start = "92772696K";
      keyboard.enable = true;
      networking.hostName = "laptop";
    };

    cli = {
      claude-code.enable = true;
      docker.enable = true;
      proton-pass-cli.enable = true;
    };

    apps.steam.enable = true;
    apps.signal.enable = true;

    dev = {
      dart.enable = true;
      java.enable = true;
      rust.enable = true;
      typst.enable = true;
    };
  };

  hosts.laptop.hardware = {
    modulesPath,
    config,
    ...
  }: {
    imports = [(modulesPath + "/installer/scan/not-detected.nix")];

    boot.initrd = {
      availableKernelModules = ["nvme" "rtsx_pci_sdmmc" "xhci_pci"];
      kernelModules = ["dm-snapshot"];
    };
    boot.kernelModules = ["kvm-intel"];

    networking.useDHCP = lib.mkDefault true;

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
