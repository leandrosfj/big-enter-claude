# big-enter-claude

Transforma um **Big Enter** (aquele teclado USB de uma tecla gigante) num botão de ditado para o **app Claude no Mac**:

- **1º clique:** traz o Claude para frente e liga o ditado do Claude (o mesmo do atalho **Cmd+D**) no chat que estiver aberto.
- **2º clique:** para o ditado e **envia** a mensagem.

Os outros teclados continuam funcionando normalmente. Só o dispositivo que você escolher vira botão de ditado.

## Requisitos

- macOS com o [app Claude](https://claude.ai/download) instalado
- O Big Enter (ou qualquer teclado USB de uma tecla que mande Enter)
- [Homebrew](https://brew.sh), ou o [Hammerspoon](https://www.hammerspoon.org) instalado na mão

## Instalação

1. Conecte o Big Enter no Mac.
2. Baixe este repositório (botão **Code → Download ZIP**, ou `git clone`).
3. No Terminal, dentro da pasta:

   ```bash
   bash install.sh
   ```

4. O instalador lista os teclados conectados. Escolha o número do Big Enter (normalmente aparece como **"USB Keyboard"**).
5. O Mac vai pedir para o **Hammerspoon** controlar o computador (Acessibilidade). Permita.
6. No ícone do Hammerspoon na barra de menus, clique em **Reload Config**.

Teste: clique no Big Enter, fale, clique de novo.

## Como funciona

1. **Separar o Big Enter dos outros teclados.** Cada dispositivo USB tem um par de IDs (VendorID e ProductID). Com o `hidutil`, que já vem no macOS, o Enter **só desse dispositivo** passa a mandar **F18**, uma tecla que nenhum app usa.
2. **Reagir ao F18.** O [Hammerspoon](https://www.hammerspoon.org) (gratuito e de código aberto) roda o `bigenter.lua`, que alterna entre ligar o ditado (Cmd+D) e parar e enviar (Cmd+D + Enter).
3. **Manter funcionando.** O remapeamento é reaplicado quando o Big Enter é reconectado ou o Mac acorda, e o Hammerspoon abre junto com o Mac.

Nada é gravado no hardware. Em outro computador, o Big Enter continua sendo um Enter comum.

## Ajustes

Edite `~/.hammerspoon/bigenter_config.lua` e clique em **Reload Config** no Hammerspoon:

| Opção | Padrão | Para que serve |
|---|---|---|
| `sendDelay` | `0.8` | Segundos entre parar o ditado e apertar Enter. Aumente se o fim do texto sair cortado. |
| `resetAfter` | `300` | Depois de tantos segundos "ditando", o próximo clique volta a ligar o ditado. |

Se o liga/desliga sair de sincronia (por exemplo, se você parar o ditado pelo teclado), aperte **Ctrl+Opt+Cmd+B** para zerar.

## Sobre a permissão do Hammerspoon

Para apertar Cmd+D e Enter dentro do Claude, o Hammerspoon precisa da permissão de controlar o Mac (Acessibilidade). Ela é poderosa: o app consegue apertar teclas e clicar em qualquer programa. Qualquer ferramenta de atalho que faça isso precisa da mesma permissão.

- O script deste repositório é curto, não acessa a internet e não lê o que você digita. Só reage ao F18.
- O Hammerspoon executa **qualquer** script colocado em `~/.hammerspoon`. Não coloque ali configurações de fontes em que você não confia.

## Desinstalar

```bash
bash uninstall.sh
```

Remove o script, desfaz o remapeamento e pergunta se você quer remover o Hammerspoon também.

## Problemas comuns

- **Nada acontece ao clicar:** confira se o Hammerspoon está aberto (ícone na barra de menus) e se ele tem a permissão em Ajustes → Privacidade e Segurança. Depois clique em **Reload Config**.
- **O Big Enter ainda manda Enter:** reconecte o Big Enter ou clique em **Reload Config**.
- **O Big Enter não faz nada e o Hammerspoon está fechado:** abra o Hammerspoon, ou reconecte o Big Enter para ele voltar a ser um Enter comum.
- **Enviou antes de terminar a transcrição:** aumente o `sendDelay`.
- **O Cmd+D não liga o ditado:** confira no app Claude se o atalho de ditado continua sendo Cmd+D.

## Licença

MIT
