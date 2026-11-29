# hibernate-recovery

Depois de uma hibernação, no Galaxy Book, o driver do teclado (`samsung_galaxybook`) precisa ser recarregado e os alto-falantes voltam mudos. Duas units systemd resolvem isso:

- `galaxybook-save-backlight.service` guarda o brilho do teclado em `/run` antes de hibernar;
- `galaxybook-recover.service` roda na volta: recarrega o driver `samsung_galaxybook`, restaura o brilho e reconecta o áudio SOF (para por um instante o PipeWire e o WirePlumber da sessão, faz unbind/bind do dispositivo e sobe os serviços de novo).

Instalação: `sudo ./instalar.sh` (cria snapshot snapper antes). Para atualizar uma instalação existente, `sudo ./instalar.sh --atualizar`: sobrescreve os três arquivos e guarda `<arquivo>.bak` de cada um que mudou. Para remover, `sudo ./desinstalar.sh`.

O usuário da sessão de áudio é o de uid 1000. Para outro, crie `/etc/default/galaxybook-hibernate-recovery` com `GALAXYBOOK_USER=<usuário>`. Se o usuário não existir, o teclado é recuperado e só o áudio deixa de ser reinicializado. O `desinstalar.sh` não apaga esse arquivo.

## Só a hibernação simples é suportada

As units estão presas a `systemd-hibernate.service` e `hibernate.target`, ou seja, a `systemctl hibernate`. Com `systemctl suspend-then-hibernate` ou `systemctl hybrid-sleep` o systemd usa outras units (`systemd-suspend-then-hibernate.service`, `systemd-hybrid-sleep.service`) e a recuperação não roda.

Elas não foram estendidas a esses modos porque, nos dois, a volta pode ser de uma suspensão comum, e uma unit ordenada depois do serviço de sono não tem como saber qual foi o caso:

- em `hybrid-sleep` a imagem vai para o disco, mas a máquina dorme em RAM; se a bateria não acabar, a volta é de suspensão;
- em `suspend-then-hibernate` a máquina primeiro suspende e só hiberna depois de `HibernateDelaySec=` ou com bateria baixa; se for acordada antes, a volta é de suspensão.

Rodar a recuperação depois de uma suspensão comum desconectaria o áudio sem necessidade, a cada vez, e o problema que ela corrige só foi observado depois de hibernação. Em `suspend-then-hibernate`, a distinção existe apenas para os hooks em `/usr/lib/systemd/system-sleep/` (variável `SYSTEMD_SLEEP_ACTION`, que vale `suspend`, `hibernate` ou `suspend-after-failed-hibernate`), mas lá o `user.slice` está congelado e não dá para parar os serviços de áudio da sessão (ver `man systemd-suspend.service`). Em `hybrid-sleep`, nem os hooks distinguem: a variável vale sempre `hybrid-sleep`, tenha a volta sido da RAM ou do disco.
