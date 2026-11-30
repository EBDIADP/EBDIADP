# Importar agenda por arquivo CSV

A agenda pode receber aulas de um arquivo CSV exportado da planilha, sem conexão OAuth com o Google.

## Preparar o arquivo

No Google Sheets, abra a aba com as aulas e escolha **Arquivo → Fazer download → Valores separados por vírgula (.csv)**. Salve o arquivo no computador ou no celular.

A primeira linha precisa ter estes cabeçalhos:

- **Data**
- **Turma**
- **Tema**
- **Professor** (opcional)
- **Tópicos** (opcional)

Use datas no formato `DD/MM/AAAA` ou `AAAA-MM-DD`. O importador reconhece CSV separado por vírgulas ou ponto e vírgula. Cada linha preenchida representa uma aula; o limite é 500 por arquivo.

## Importar no app

1. Abra **Agenda** e escolha **Importar arquivo CSV**.
2. Selecione o arquivo salvo.
3. Confira a prévia: linhas inválidas mostram o motivo, duplicatas são ignoradas e conflitos de professor aparecem como aviso.
4. Toque em **Importar** para gravar as aulas válidas.

Aulas que já existem são mantidas, inclusive chamadas já registradas. A importação não altera presenças nem chamadas.
