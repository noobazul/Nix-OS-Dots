{
  config,
  lib,
  pkgs,
  ...
}:

# Certificado TLS para o krdpserver (usado pelo Monitor Virtual do KDE
# Connect via KRDC). O krdpserver NÃO gera o certificado sozinho: quem gera é
# o KCM do Sistema, e se o usuário nunca abriu esse KCM o servidor sai com
# "A valid TLS certificate and key is required for the server to run!".
# Este módulo gera o certificado por usuário na ativação e abre a faixa de
# portas usada pelo plugin do KDE Connect (5901 em diante).
let
  cfg = config.services.krdpCertificates;
in
{
  options.services.krdpCertificates.users = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ "efraim" ];
    description = ''
      Usuários para os quais gerar certificado/chave do krdpserver e configurar
      ~/.config/krdpserverrc. Também abre as portas TCP 5900-5920 no firewall.
    '';
  };

  config = lib.mkIf (cfg.users != [ ]) {
    networking.firewall.allowedTCPPortRanges = [
      {
        from = 5900;
        to = 5920;
      }
    ];

    system.activationScripts.krdpCertificates = {
      deps = [ "users" ];
      text =
        let
          quotedUsers = lib.concatMapStringsSep " " lib.escapeShellArg cfg.users;
        in
        ''
          for user in ${quotedUsers}; do
            home="$(${lib.getExe' pkgs.glibc "getent"} passwd "$user" | ${pkgs.coreutils}/bin/cut -d: -f6)" || continue
            [ -n "$home" ] || continue
            group="$(${pkgs.coreutils}/bin/id -gn "$user" 2>/dev/null || echo "$user")"
            dir="$home/.local/share/krdpserver"
            cert="$dir/krdp.crt"
            key="$dir/krdp.key"
            cfg="$home/.config/krdpserverrc"

            if [ ! -s "$cert" ] || [ ! -s "$key" ]; then
              ${pkgs.coreutils}/bin/install -d -m 700 -o "$user" -g "$group" "$dir"
              ${lib.getExe pkgs.openssl} req -x509 -new -nodes -newkey rsa:2048 \
                -keyout "$key" -out "$cert" -days 3650 -batch -subj "/CN=krdpserver" >/dev/null 2>&1 || true
              if [ -s "$cert" ] && [ -s "$key" ]; then
                ${pkgs.coreutils}/bin/chown "$user:$group" "$cert" "$key"
                ${pkgs.coreutils}/bin/chmod 600 "$key"
                ${pkgs.coreutils}/bin/chmod 644 "$cert"
              fi
            fi

            if [ -s "$cert" ] && [ -s "$key" ]; then
              ${pkgs.coreutils}/bin/install -d -m 700 -o "$user" -g "$group" "$home/.config"
              ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$cfg" --group General --key Certificate "$cert" || true
              ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$cfg" --group General --key CertificateKey "$key" || true
              ${pkgs.coreutils}/bin/chown "$user:$group" "$cfg" || true
              ${pkgs.coreutils}/bin/chmod 600 "$cfg" || true
            fi
          done
        '';
    };
  };
}
