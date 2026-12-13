# Etapa 11 — Zoom livre e arraste no mapa

**Data:** 2026-12-13 · **Código:** `site/js/map.js` (`bindGestures`, `zoomAt`, `panBy`, `worldBox`)

## Objetivo

Afastar o mapa até ver a América do Sul inteira, com a roda do mouse ou com os dedos no celular, e mover o mapa arrastando com o botão esquerdo.

## Gestos

| Gesto | Efeito |
| --- | --- |
| Roda do mouse | Zoom em torno do cursor. Para baixo afasta; para cima aproxima. A pinça do touchpad (wheel + `ctrlKey`) também funciona. |
| Arrastar com o botão esquerdo | Move o mapa. Arrastes curtos (< 5 px) continuam sendo clique, e o clique que encerra um arraste não seleciona nada. |
| Dois dedos (celular) | Pinça para o zoom e arraste com dois dedos para mover. **Um dedo continua rolando a página** (`touch-action: pan-x pan-y`). |
| Botão **Centralizar** | Aparece no canto da barra do mapa quando o enquadramento foi alterado. Volta, com animação, ao enquadramento do nível atual. |

O texto de ajuda do nível país ganhou "Roda do mouse ou dois dedos: zoom · Arraste para mover", nos três idiomas.

## Limites

- **Afastar:** até o viewBox cobrir a "área do mundo" (`worldBox`). Ela é o Brasil somado ao contorno dos países vizinhos, com 3 % de margem. Em vistas maiores que essa área, o mapa fica centralizado.
- **Aproximar:** até 2,5x além do enquadramento do nível, o mesmo limite usado ao abrir uma cidade, porque a malha simplificada fica grosseira com mais zoom.
- **No limite,** a roda do mouse deixa de ser capturada e a página volta a rolar normalmente. Assim ninguém fica preso no mapa ao rolar a página.
- **Navegação:** clicar numa região, estado ou cidade, voltar, usar o breadcrumb etc. sempre leva ao enquadramento padrão do novo nível.

## Ajustes ligados

- **Ilhas distantes:** o `build_south_america.py` passou a recortar os países pela caixa do continente (`CONTINENT_BOX`). Antes, Galápagos, Ilha de Páscoa e Juan Fernández esticavam o limite do zoom para o meio do Pacífico.
- **Rótulos:** têm tamanho fixo na tela. Ao afastar, diminuem até 70 %. Na vista do continente (mais de 1,5x o enquadramento do nível) somem, porque poluiriam o mapa. São refeitos 140 ms depois que o gesto para.
- **Animação de navegação:** durante a animação, os gestos são ignorados, para não brigar com ela.

## Verificação

- **e2e:** a roda afasta mais de 1,3x, o "Centralizar" aparece, e ao clicar nele o viewBox volta exatamente ao inicial.
- **Chrome, desktop:**
  - a roda afasta até mostrar a América do Sul inteira, e no limite a página rola;
  - o arraste move o mapa sem mudar o endereço;
  - "Centralizar" volta ao início;
  - um clique comum continua abrindo a região.
- **Chrome, celular (390×844, toque simulado via CDP):**
  - a pinça afasta até o continente sem rolar a página;
  - o arraste com dois dedos funciona.
