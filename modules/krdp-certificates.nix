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
  # Configuração deste módulo (lista de usuários que receberão certificado).
  cfg = config.services.krdpCertificates;
in
{
  # Opção declarada pelo módulo: serviços.krdpCertificates.users.
  options.services.krdpCertificates.users = lib.mkOption {
    # Lista de nomes de usuários do sistema.
    type = lib.types.listOf lib.types.str;
    # Por padrão não faz nada (o host precisa optar por habilitar).
    default = [ ];
    example = [ "efraim" ];
    description = ''
      Usuários para os quais gerar certificado/chave do krdpserver e configurar
      ~/.config/krdpserverrc. Também abre as portas TCP 5900-5920 no firewall.
    '';
  };

  # Só aplica firewall/ativação se pelo menos um usuário foi configurado.
  config = lib.mkIf (cfg.users != [ ]) {
    # O plugin do KDE Connect inicia o krdpserver na porta 5901 e incrementa;
    # abre uma faixa segura de 5900 a 5920 para o servidor RDP.
    networking.firewall.allowedTCPPortRanges = [
      {
        from = 5900;
        to = 5920;
      }
    ];

    # Script executado pelo systemd na ativação do sistema (nixos-rebuild switch/boot).
    system.activationScripts.krdpCertificates = {
      # Roda depois da criação dos usuários (precisa dos diretórios home).
      deps = [ "users" ];
      # Monta o script shell com os usuários escapados com segurança.
      text =
        let
          quotedUsers = lib.concatMapStringsSep " " lib.escapeShellArg cfg.users;
        in
        ''
          # Percorre cada usuário configurado.
          for user in ${quotedUsers}; do
            # Descobre o diretório home do usuário via getent passwd.
            home="$(${lib.getExe' pkgs.glibc "getent"} passwd "$user" | ${pkgs.coreutils}/bin/cut -d: -f6)" || continue
            [ -n "$home" ] || continue
            # Descobre o grupo primário do usuário para corrigir dono dos arquivos.
            group="$(${pkgs.coreutils}/bin/id -gn "$user" 2>/dev/null || echo "$user")"
            # Caminhos onde o krdpserver procura certificado/chave e configuração.
            dir="$home/.local/share/krdpserver"
            cert="$dir/krdp.crt"
            key="$dir/krdp.key"
            cfg="$home/.config/krdpserverrc"

            # Só gera se o certificado ou a chave ainda não existirem/estiverem vazios.
            if [ ! -s "$cert" ] || [ ! -s "$key" ]; then
              # Cria a pasta com permissão restrita (700) e dono correto.
              ${pkgs.coreutils}/bin/install -d -m 700 -o "$user" -g "$group" "$dir"
              # Gera chave RSA 2048 e certificado autoassinado válido por 10 anos.
              ${lib.getExe pkgs.openssl} req -x509 -new -nodes -newkey rsa:2048 \
                -keyout "$key" -out "$cert" -days 3650 -batch -subj "/CN=krdpserver" >/dev/null 2>&1 || true
              # Se a geração deu certo, ajusta dono e permissões (chave 600, cert 644).
              if [ -s "$cert" ] && [ -s "$key" ]; then
                ${pkgs.coreutils}/bin/chown "$user:$group" "$cert" "$key"
                ${pkgs.coreutils}/bin/chmod 600 "$key"
                ${pkgs.coreutils}/bin/chmod 644 "$cert"
              fi
            fi

            # Se certificado/chave existem, aponta os caminhos no krdpserverrc.
            if [ -s "$cert" ] && [ -s "$key" ]; then
              # Garante a existência de ~/.config com permissão 700.
              ${pkgs.coreutils}/bin/install -d -m 700 -o "$user" -g "$group" "$home/.config"
              # Escreve [General] Certificate=<caminho do .crt>.
              ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$cfg" --group General --key Certificate "$cert" || true
              # Escreve [General] CertificateKey=<caminho da .key>.
              ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$cfg" --group General --key CertificateKey "$key" || true
              # Corrige dono/permissões do arquivo de configuração gerado.
              ${pkgs.coreutils}/bin/chown "$user:$group" "$cfg" || true
              ${pkgs.coreutils}/bin/chmod 600 "$cfg" || true
            fi
          done
        '';
    };
  };
}
