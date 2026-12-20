# Mascotes Penny e Max

Ilustrações vetoriais (SVG) dos mascotes, geradas por `generate.py` (só biblioteca padrão do Python).

```
python3 packages/mascots/generate.py   # reescreve packages/mascots/svg
```

- 2 personagens x 6 cores oficiais x 7 poses (`happy`, `calm`, `worried`, `sad`, `celebrate`,
  `coin`, `welcome`): `svg/<personagem>-<cor>-<pose>.svg`. Cores: `purple`, `lilac`, `blue`, `mint`,
  `yellow`, `coral`.
- Penny: a cor escolhida é a pelagem. Max: o pelo é creme e a cor escolhida tinge orelhas, cauda e
  manchas (a referência do Gildo mostra o Max assim, com azul).
- Sem filtros nem máscaras, só caminhos e degradês, para o mesmo resultado no `flutter_svg` e no navegador.
- Os pares (Penny e Max juntos) são montados pelos clientes lado a lado.
- Primeira versão estilizada, mais plana que o 3D de referência; a fidelidade é refinada nas próximas rodadas.
