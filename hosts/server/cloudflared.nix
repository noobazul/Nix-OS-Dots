{ config, pkgs, ... }:

{
  # Túnel do tipo "remotely managed": o hostname/ingress (ex: jellyfin.seudominio.com
  # -> http://127.0.0.1:8096) é configurado no painel do Cloudflare Zero Trust.
  # Aqui no NixOS só entra o token, que vem do sops-nix (nunca fica no /nix/store).
  environment.systemPackages = [ pkgs.cloudflared ];

  systemd.services.cloudflared = {
    description = "Cloudflare Tunnel";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      # O systemd lê /run/secrets/cloudflared-token como root e o disponibiliza
      # somente para este serviço em $CREDENTIALS_DIRECTORY/token (%d/token).
      LoadCredential = "token:${config.sops.secrets.cloudflared-token.path}";
      ExecStart =
        "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
      Restart = "on-failure";
      RestartSec = "5s";
      DynamicUser = true;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
    };
  };
}
