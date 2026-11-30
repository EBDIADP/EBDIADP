# Configurar importação do Google Sheets

A integração lê somente a planilha que o administrador escolher no seletor do Google. O app usa a permissão `drive.file`; o token fica apenas na memória da página e o código não grava nele nem no Supabase. A leitura usa a primeira aba e aceita até 500 aulas por importação.

## Configuração única no Google Cloud

1. Crie ou escolha um projeto em [Google Cloud Console](https://console.cloud.google.com/).
2. Ative as APIs **Google Picker API** e **Google Sheets API**.
3. Configure a tela de consentimento OAuth e, durante a configuração, adicione a conta Google que vai testar como usuário de teste.
4. Crie uma **API key**. Restrinja-a:
   - por site ao domínio publicado do EBD e a `https://docs.google.com/*`;
   - por API à **Google Picker API**.
5. Crie uma credencial **OAuth client ID** do tipo **Web application**. Em **Authorized JavaScript origins**, informe a origem do EBD (somente protocolo e domínio, sem caminho).
6. Anote o número do projeto Google Cloud, que será o **App ID** do Picker.

## Ativar no app

No início de `startEbd()`, procure:

```js
const GOOGLE_SHEETS={clientId:'',apiKey:'',appId:''};
```

Preencha com o OAuth client ID, a API key restrita e o número do projeto:

```js
const GOOGLE_SHEETS={
  clientId:'SEU_CLIENT_ID',
  apiKey:'SUA_API_KEY_RESTRITA',
  appId:'NUMERO_DO_PROJETO'
};
```

Esses valores de navegador não são segredos; a API key deve continuar restrita. Não coloque um client secret, chave `sb_secret_` ou `service_role` no HTML.

Depois de publicar essa configuração, a aba **Agenda** terá o botão **Importar do Google Sheets**. A primeira linha da primeira aba deve ter os cabeçalhos **Data**, **Turma** e **Tema**; **Professor** e **Tópicos** são opcionais. Use datas `DD/MM/AAAA` ou `AAAA-MM-DD`.

O app mostra uma prévia. Datas inválidas, turmas ou professores não cadastrados e aulas fora do domingo (para quem não é gestor) ficam sinalizados. Duplicatas de turma/data são ignoradas; aulas já existentes, inclusive as que têm chamada, permanecem intactas. Professor escalado em outra turma no mesmo dia aparece como aviso.
