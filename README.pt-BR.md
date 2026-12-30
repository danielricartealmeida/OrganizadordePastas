<p align="center"><a href="README.md"><img src="assets/monthflow/lang-en.svg" alt="English"></a> <a href="README.pt-BR.md"><img src="assets/monthflow/lang-pt-active.svg" alt="Português"></a></p>

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/monthflow/header-dark.svg"><img src="assets/monthflow/header-light.svg" alt="MonthFlow" width="100%"></picture></p>

<p align="center"><strong>Organize os meses do ano em poucos cliques.</strong></p>
<p align="center">Crie e padronize pastas mensais para seus documentos no Windows.</p>

<p align="center"><img src="assets/monthflow/windows.svg" alt="Windows" height="28">　<strong>Batch · PowerShell · Windows Forms</strong></p>

## ✨ Funcionalidades

<table width="100%">
<tr><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/calendar.svg" alt="" width="43"><br><strong>12 meses</strong><br>Cria os meses ausentes.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/folder.svg" alt="" width="43"><br><strong>Pasta de destino</strong><br>Crie ou reutilize uma pasta.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td></tr>
<tr><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/standard.svg" alt="" width="43"><br><strong>Padronização opcional</strong><br>Ajusta nomes de meses existentes.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/protect.svg" alt="" width="43"><br><strong>Conflitos informados</strong><br>Informa meses duplicados.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td></tr>
</table>

## O que ele faz

- Cria pastas de `01 - Janeiro` até `12 - Dezembro`.
- Permite escolher a pasta-base e o nome da pasta que receberá os meses.
- Reutiliza uma pasta existente quando o nome informado corresponde a ela.
- Opcionalmente, padroniza nomes existentes, como `JANEIRO` para `01 - Janeiro`.
- Mostra o resultado das operações e informa conflitos encontrados.

## Como usar

1. Execute o arquivo `.bat` e mantenha o terminal aberto durante o uso.
2. Clique em **Selecionar...** e escolha a pasta-base.
3. Informe o nome da pasta que receberá os meses.
4. Para renomear meses existentes, marque **Padronizar meses existentes**.
5. Clique no botão de criar/organizar e confira o resultado.

### Exemplo: organizar uma pasta existente

Imagine que você tenha uma pasta chamada `2026` dentro de `Documentos` e queira organizar os meses nela:

- Selecione a pasta `Documentos`.
- Digite `2026` no campo de nome.
- Marque **Padronizar meses existentes** se quiser ajustar os nomes das pastas de meses que já estiverem lá.
- Clique no botão de criar/organizar.

O programa criará os meses ausentes dentro de `Documentos\\2026` e padronizará os nomes reconhecidos se a opção estiver marcada.

Se a pasta `2026` ainda não existir, ela será criada.

<details>
<summary><strong>Observações</strong></summary>

- O programa atua somente nos meses diretamente dentro da pasta de destino.
- Os arquivos dentro dos meses permanecem em suas respectivas pastas.
- Se houver mais de uma pasta reconhecida para o mesmo mês, o programa informa o conflito e não altera aquele mês.
- O programa não renomeia a pasta principal nem mescla pastas duplicadas.

</details>

<details>
<summary><strong>Tecnologias</strong></summary>

Batch e Windows PowerShell, com interface em Windows Forms.

</details>

<details>
<summary><strong>Desenvolvimento</strong></summary>

O projeto atende à necessidade que motivou sua criação. Melhorias e novas funcionalidades poderão ser adicionadas futuramente.


> The executable must be rebuilt from the updated source before release. / O executável precisa ser recriado a partir do código atualizado antes da publicação.

</details>