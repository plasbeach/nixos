# NetworkManager (iwd backend), firewall, DNS.
{ pkgs, ... }:

{
  networking = {
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      plugins = [ pkgs.networkmanager-openvpn ];
    };

    # Replaces ufw: deny incoming, allow outgoing
    firewall = {
      enable = true;
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
    };
  };

  services.resolved.enable = true;

  # SSH client is always there; uncomment to accept incoming SSH.
  # services.openssh.enable = true;
  programs.ssh.startAgent = false; # gnome-keyring provides the agent
}
