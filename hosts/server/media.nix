{ ... }:

{
  users.groups.media = { };

  systemd.tmpfiles.rules = [
    # tipo caminho               modo  dono  grupo  idade
    "d /srv/media               2775  root  media  -"
    "d /srv/media/downloads     2775  root  media  -"
    # complete: séries, filmes e animes
    "d /srv/media/series        2775  root  media  -"
    "d /srv/media/filmes        2775  root  media  -"
    "d /srv/media/animes        2775  root  media  -"
  ];
}
