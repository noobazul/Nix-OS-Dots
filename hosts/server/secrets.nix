{ ... }:

{
  # Configuração do sops-nix para o Server.
  #
  # Como funciona:
  #   .sops.yaml           -> lista as chaves públicas autorizadas (pode ir no git)
  #   secrets/server.yaml  -> arquivo CIFRADO (pode ir no git)
  #   /var/lib/sops-nix/key.txt -> chave privada age, SÓ no servidor (NUNCA no git)
  #   /run/secrets/<nome>  -> onde o sops-nix escreve o valor descriptografado
  sops = {
    # A chave privada fica fora do repositório, em /var/lib/sops-nix/key.txt.
    # Gerada no servidor com: age-keygen -o /var/lib/sops-nix/key.txt
    age = {
      keyFile = "/var/lib/sops-nix/key.txt";
      sshKeyPaths = [ ];
    };

    # Arquivo cifrado usado por padrão por todos os sops.secrets.<nome>.
    defaultSopsFile = ../../secrets/server.yaml;

    secrets.cloudflared-token = {
      # Só root (ou o systemd, via LoadCredential) consegue ler.
      mode = "0400";
      # Se o token mudar no arquivo cifrado, reinicia o cloudflared.
      restartUnits = [ "cloudflared.service" ];
    };
  };
}
