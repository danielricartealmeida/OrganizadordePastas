<p align="left">
  <a href="README.md"><img src="assets/english-badge.png" alt="English"></a>
  <a href="README.pt-BR.md"><img src="assets/portuguese-badge.png" alt="Português"></a>
</p>

# MonthFlow

O MonthFlow nasceu da necessidade de criar, com frequência, pastas para arquivos gerados ao longo do ano: registros de caixa, PDFs de notas fiscais, imagens de documentos, entre outros.

Para simplificar esse trabalho repetitivo, desenvolvi esta ferramenta com auxílio do ChatGPT.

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

## Observações

- O programa atua somente nos meses diretamente dentro da pasta de destino.
- Os arquivos dentro dos meses permanecem em suas respectivas pastas.
- Se houver mais de uma pasta reconhecida para o mesmo mês, o programa informa o conflito e não altera aquele mês.
- O programa não renomeia a pasta principal nem mescla pastas duplicadas.

## Tecnologias

Batch e Windows PowerShell, com interface em Windows Forms.

## Desenvolvimento

O projeto atende à necessidade que motivou sua criação. Melhorias e novas funcionalidades poderão ser adicionadas futuramente.


> The executable must be rebuilt from the updated source before release. / O executável precisa ser recriado a partir do código atualizado antes da publicação.
