# Otimizador Galaxy A06 (sem reset)

Script para Windows que usa o **ADB** para fazer backup dos arquivos e otimizar um Samsung Galaxy A06 (funciona também em outros Android 11+) **sem resetar e sem root**. Nada é apagado do celular, e tudo o que o script muda pode ser desfeito.

## O que ele faz

| Opção | Ação |
|---|---|
| 1 | Backup para o PC: DCIM, Pictures, Movies, Music, Documents, Download, Recordings e mídias do WhatsApp/WhatsApp Business |
| 2 | Otimização: limpa cache, fecha apps em segundo plano, animações 0,5x, TRIM do armazenamento e otimização dos apps (`bg-dexopt-job`) |
| 3 | Desativa apps pré-instalados sem uso (Facebook de sistema, Dicas, Game Launcher, Samsung Free, AR Emoji, Kids, Bixby), com confirmação |
| 4 | Desfaz: reativa os apps e volta as animações ao normal |
| 5 | Backup + otimização |

## Como usar

1. No celular: **Configurações → Sobre o telefone → Informações do software** → toque 7x em **Número de compilação**.
2. Em **Opções do desenvolvedor**, ative a **Depuração USB**.
3. Baixe o [SDK Platform-Tools para Windows](https://developer.android.com/tools/releases/platform-tools) e extraia.
4. Coloque `Otimizar_A06.bat` dentro da pasta `platform-tools` e abra com dois cliques.
5. Ligue o cabo USB e toque em **Permitir** no celular.

Depois de terminar, você pode desligar a Depuração USB.

## Avisos

- Confira o backup no PC antes de apagar qualquer coisa do celular.
- Contatos e conversas do WhatsApp não são copiados pelo cabo: use a conta Google/Samsung e o backup do próprio WhatsApp.
- Use por sua conta e risco.

## Licença

MIT
