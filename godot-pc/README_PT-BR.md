# Crashline 3D — migração para Godot (base inicial para PC)

Este pacote é uma **base de migração**, não uma conversão completa do jogo original.

## O que já está nesta base
- Projeto Godot 4.x com cena principal.
- Base de ambiente 3D, luz direcional com sombras e tonemapping.
- Blockouts iniciais para os cinco tipos de mapa identificados no HTML: Cidade, Grand Canyon, Itália, Pista de corrida e mapa de testes.
- Controlador inicial de veículo com os sete perfis de carros encontrados no HTML:
  Picape Offroad, Sedan, Coupé Esportivo, Superesportivo, Clássico V12, Buggy e Van.
- Controles de teclado: W/S ou setas para acelerar/frear, A/D ou setas para direção, Espaço para freio de mão, R para reposicionar.

## Importante: o que ainda NÃO foi portado
A versão HTML de origem contém sistemas adicionais que precisam ser migrados e testados individualmente:
- deformação geométrica localizada e destacamento de peças;
- veículos de tráfego, frota e troca de veículo;
- sistema de polícia, perseguição, captura e sirenes;
- clima manual, horário manual, chuva e áudio;
- HUD completo, câmera com modos, reparo e estatísticas;
- geometria final, texturas e objetos específicos dos mapas;
- menus e presets de qualidade.

Os blockouts desta base são apenas para validar a estrutura e não substituem os cinco mapas originais.

## Abrir no Godot
1. Instale Godot 4.x no computador.
2. Extraia o ZIP.
3. No Godot Project Manager, escolha **Import**.
4. Selecione o arquivo `project.godot` desta pasta.
5. Abra o projeto e pressione F6/F5 para executar.

## Direção técnica
O alvo principal é PC. Para a versão final, avaliar Godot 4 com renderer Forward+ e recursos de qualidade alta/ultra. Esta base usa Compatibility para maximizar a chance de abrir em diferentes computadores; trocar para Forward+ deve ser feito depois de verificar a GPU e os efeitos desejados.

A física padrão de `VehicleBody3D` é apenas um ponto de partida. A meta de comportamento do Crashline exige calibração e possivelmente um controlador veicular customizado, com suspensão por roda, transferência de carga, pneus, colisões entre peças e deformação de malha.

**Não substitua o HTML publicado por este protótipo.** Mantenha o repositório e a versão web atual até a migração estar funcional.
