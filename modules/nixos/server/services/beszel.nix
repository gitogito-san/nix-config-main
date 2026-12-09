{ config, ... }:

{
  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
    port = 8090;
  };

  services.beszel.agent = {
    enable = true;
    environment = {
      PORT = "45876";
    };
  };

  systemd.services.beszel-agent.serviceConfig.EnvironmentFile =
    config.age.secrets.beszelAgentEnv.path;

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8090 ];
}
