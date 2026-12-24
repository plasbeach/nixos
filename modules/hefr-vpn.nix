# The school's VPN (HEFR, vpn.hefr.ch), only on plasbeach's own machine.
#
# It is a Cisco Secure Client VPN: openconnect speaks its protocol, and the
# login is the Microsoft 365 one (with the second factor) in the browser, after
# "Login" in the small window. Nothing personal is stored here.
#
#   hefr-vpn          connect, or disconnect when connected
#   hefr-vpn up | down | status
{ lib, pkgs, ... }:

let
  id = "hefr";
  uuid = "c0a7f1e4-5d0b-4c55-9f0e-6b1d2a7e83c9";
  gateway = "vpn.hefr.ch";
  # the server refuses the plugin's own name, but takes openconnect's
  useragent = "AnyConnect-compatible OpenConnect VPN Agent";
  service = "org.freedesktop.NetworkManager.openconnect";

  hefr-vpn = pkgs.writeShellApplication {
    name = "hefr-vpn";
    runtimeInputs = [
      pkgs.networkmanager
      pkgs.libnotify
    ];
    text = ''
      say() {
        echo "$1"
        notify-send -a "HEFR VPN" "HEFR VPN" "$1" 2>/dev/null || true
      }
      connected() { nmcli -g UUID connection show --active | grep -qx ${uuid}; }

      up() {
        if connected; then say "Already connected"; return; fi
        # The login window of NetworkManager's plugin. It prints what it got as
        # a name on one line and its value on the next.
        local answer key value secrets=""
        answer=$(printf '%s\n' \
          DATA_KEY=gateway DATA_VAL=${gateway} \
          DATA_KEY=protocol DATA_VAL=anyconnect \
          DATA_KEY=useragent 'DATA_VAL=${useragent}' \
          DONE QUIT |
          ${pkgs.networkmanager-openconnect}/libexec/nm-openconnect-auth-dialog \
            -u ${uuid} -n HEFR -s ${service} -i) || true
        while IFS= read -r key && IFS= read -r value; do
          case $key in
            cookie | gateway | gwcert | resolve) secrets+="vpn.secrets.$key:$value"$'\n' ;;
          esac
        done <<<"$answer"
        case $secrets in
          *vpn.secrets.cookie:?*) ;;
          *) say "Login cancelled"; return 1 ;;
        esac
        # through a pipe: the session cookie is never written to the disk
        if nmcli connection up uuid ${uuid} passwd-file <(printf '%s' "$secrets"); then
          say "Connected"
        else
          say "Could not connect"
          return 1
        fi
      }

      down() {
        if ! connected; then say "Not connected"; return; fi
        nmcli connection down uuid ${uuid} && say "Disconnected"
      }

      case ''${1:-toggle} in
        up) up ;;
        down) down ;;
        toggle) if connected; then down; else up; fi ;;
        status) if connected; then echo connected; else echo disconnected; fi ;;
        *) echo "usage: hefr-vpn [up|down|status]" >&2; exit 1 ;;
      esac
    '';
  };
in
{
  networking.networkmanager = {
    plugins = [ pkgs.networkmanager-openconnect ];
    ensureProfiles.profiles.${id} = {
      connection = {
        inherit id uuid;
        type = "vpn";
        autoconnect = false;
      };
      vpn = {
        service-type = service;
        inherit gateway useragent;
        protocol = "anyconnect";
        # asked at each login, never saved
        cookie-flags = 2;
        gateway-flags = 2;
        gwcert-flags = 2;
        resolve-flags = 2;
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };

  environment.systemPackages = [
    hefr-vpn
    # in the launcher: connects, or disconnects when connected
    (pkgs.makeDesktopItem {
      name = "hefr-vpn";
      desktopName = "HEFR VPN";
      icon = "network-vpn";
      exec = lib.getExe hefr-vpn;
      categories = [ "Network" ];
    })
  ];
}
