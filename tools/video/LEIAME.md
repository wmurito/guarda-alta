# Vídeo de etapa

Grava o jogo de verdade com o gravador do Godot (`--write-movie`), seguindo um roteiro em GDScript. O roteiro
coloca o jogo no ponto certo da história, faz os cliques e aperta as teclas no tempo certo. No fim, ele devolve
o save do jogador como estava e ignora o mouse, o teclado e o controle reais durante a gravação.

```
# 1) Gravar (abre uma janela por ~35 s; 1050 quadros a 30 fps)
godot --path . --resolution 640x360 --fixed-fps 30 --write-movie /tmp/etapa1.avi \
      --quit-after 1050 res://tools/video/gravar_etapa1.tscn

# 2) Comprimir (ffmpeg; no Windows: pip install imageio-ffmpeg)
ffmpeg -i /tmp/etapa1.avi -vf "scale=1280:720:flags=neighbor" -c:v libx264 -crf 26 -preset slow \
       -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart docs/etapas/etapa1.mp4
```

O AVI do Godot não é versionado (sai com dezenas de MB). Só o MP4 final, com até ~4 MB, entra em `docs/etapas/`.

Para jogar a academia no mesmo ponto da história (19h, convite aceito e `viu_c5`), abra
`tools/video/gravar_etapa1.tscn` no editor, desligue `roteiro` no Inspetor e rode a cena (F6). Nesse modo o jogo
salva normalmente se o dia virar (`user://save.json`).
