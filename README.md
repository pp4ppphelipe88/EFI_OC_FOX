# EFI_OC_FOX

EFI OpenCore para Hackintosh no **Lenovo LOQ 15IAX9E**, organizada em fases: primeiro a instalação do macOS, depois a iGPU Intel com WhateverXe e, por fim, a RTX 3050 com o driver NullMoth.

> ⚠️ **Leia antes de bootar.** Esta EFI ainda está em fase de testes: as correções P0 (PR #1) e o SSDT-dGPU-On v6 (PR #2) estão em Pull Requests abertos, aguardando revisão e merge. O passo a passo abaixo descreve o estado **após o merge dos PRs #1 e #2**. Sem eles, a Fase 2 está com itens obrigatórios faltando (ver [Status dos PRs](#status-dos-prs)).

## Hardware alvo

| Item | Valor |
|---|---|
| Notebook | Lenovo LOQ 15IAX9E |
| CPU | Intel Core i5-12450HX |
| GPU dedicada | NVIDIA GeForce RTX 3050 6 GB |
| GPU integrada | Intel UHD Graphics (Alder Lake-HX) |
| RAM | 16 GB DDR5 |
| Armazenamento | SSD 512 GB |

## Avisos importantes

- **Este repositório é público.** Os identificadores SMBIOS (serial, MLB, UUID e ROM) que estão nas configs foram gerados para esta EFI. Nunca use o serial de um Mac real, nem copie os identificadores de outra pessoa — isso pode gerar conflito de iMessage/FaceTime e bloqueio de Apple ID. Um conjunto novo foi gerado no PR #1; os valores não estão listados aqui de propósito.
- **O painel interno do LOQ é ligado na iGPU.** Por isso a Fase 2 (NullMoth/RTX) deve ser testada **com monitor externo**. Sem a config final combinada (ainda pendente), a RTX sozinha provavelmente só terá vídeo no monitor externo.
- **A BIOS só permite modo híbrido ou só integrada** — não há opção só dGPU, nem ajuste de GPU/DVMT na BIOS. O DVMT não é exposto pela BIOS; assume-se **60 MB** (ver passo 3).
- **Não ligue os dois builds do WhateverXe ao mesmo tempo.** Eles têm o mesmo bundle ID (`org.b00t0x.WhateverXe`): só um pode estar habilitado por config.
- Os argumentos `-v keepsyms=1 debug=0x100` e `Misc > Debug` com `Target=67` estão ligados em todas as configs para testes. São certos para depurar, mas devem ser removidos no uso diário.

## Repositórios relacionados

- [nvidia-macos-driver_Fox](https://github.com/pp4ppphelipe88/nvidia-macos-driver_Fox) — fork do driver NullMoth para NVIDIA no macOS (Turing e mais novos, incluindo a RTX 30). É o driver da Fase 2.
- [WhateverXe_FOX](https://github.com/pp4ppphelipe88/WhateverXe_FOX) — fork do WhateverXe, plugin Lilu para as iGPUs Intel Xe-LP. É o driver da iGPU.

## Estrutura da EFI

```text
EFI_OC_FOX/
├── README.md                  # este arquivo
├── EFI/
│   ├── BOOT/
│   │   └── BOOTx64.efi
│   └── OC/
│       ├── OpenCore.efi
│       ├── config.plist                          # config ATIVA = WhateverXe iGPU (igual a config_WhateverXe_iGPU.plist)
│       ├── config_FASE1_Instalacao.plist         # Fase 1 — instalação
│       ├── config_FASE2_NullMoth.plist           # Fase 2 — NullMoth / RTX 3050
│       ├── config_WhateverXe_0.8.3_Oficial.plist # WhateverXe oficial 0.8.3 (referência limpa)
│       ├── config_WhateverXe_iGPU.plist          # WhateverXe iGPU (igual a config.plist)
│       ├── ACPI/                                 # SSDTs (EC, PLUG-ALT, PNLF, XOSI, dGPU-On, ...)
│       ├── Drivers/                              # HfsPlus, OpenRuntime, OpenCanopy, ResetNvramEntry, ...
│       ├── Kexts/                               # Lilu, WhateverXe, WhateverGreen, AMFIAnchor, ...
│       ├── Resources/
│       ├── Tools/
│       └── ocvalidate/                           # validador do OpenCore (macOS, Windows e Linux)
└── OEM_1/                     # dump ACPI original do LOQ, feito no Windows
    ├── dsdt.aml               # DSDT original (576.264 bytes)
    ├── ssdt.aml, ssdt1.aml … ssdt15.aml
    └── apic.aml, facp.aml, xsdt.aml, ...
```

### As configs

| Config | Uso | CSR | SMBIOS |
|---|---|---|---|
| `config.plist` (ativa) | iGPU com WhateverXe (build G614JVR, para eDP de ADL-S/HX) | `0x803` | MacBookPro16,2 |
| `config_FASE1_Instalacao.plist` | Instalação do macOS | `0x0A43` | MacBookPro16,2 |
| `config_FASE2_NullMoth.plist` | RTX 3050 com NullMoth | `0x0A43` | **iMacPro1,1 (só nesta fase, após o PR #1)** |
| `config_WhateverXe_0.8.3_Oficial.plist` | iGPU com WhateverXe oficial 0.8.3 (referência limpa) | `0x803` | MacBookPro16,2 |

O CSR é diferente por fase de propósito: `0x803` nas configs WhateverXe e `0x0A43` nas configs NullMoth/Fase 1. **Trocar de config entre fases é obrigatório** — não há um valor único que sirva para as duas.

Para trocar de fase, renomeie a config da fase para `config.plist` (faça backup da anterior). O `SecureBootModel` é `Disabled` em todas as configs.

> **Atenção:** `config.txt.plist.txt` é uma duplicata exata da Fase 1 — ignore-o (será removido na limpeza).

## BIOS

Ajuste antes de qualquer teste:

- **Modo gráfico: Híbrido** (o único modo com dGPU disponível; "só integrada" desliga a RTX).
- **Above 4G Decoding: ON** — a RTX mapeia memória acima de 4 GB.
- **CSM: OFF**.
- **VMD: OFF — crítico.** Com o VMD ligado, a GPU fica atrás do controlador `VMD0` e o macOS (que não tem driver VMD) não a vê de jeito nenhum; nenhum SSDT resolve. O SSDT-dGPU-On v6 denuncia VMD ligado no DLOG (bit `0x8000`).
- DVMT não é ajustável na BIOS do LOQ — assume-se 60 MB (ver passo 3).

## macOS alvo

- **NullMoth (Fase 2):** macOS **Sequoia 15.5 ou mais recente, ou Tahoe 26**, x86_64.
- **WhateverXe (iGPU):** de **Big Sur a Tahoe** (a tabela de compatibilidade do WhateverXe cobre Big Sur 11.7.11 até Tahoe 26.7 ou mais recente).
- Os kexts do NullMoth (`NVRM`, `NVAccel`, `NVRMFB`, `NVRMAGDC`) **não** vão para `EFI/OC/Kexts` — eles são instalados em `/Library/Extensions` pelo instalador do driver (app 1401, recomendado, ou `install.sh`).

## Passo a passo

### Passo 0 — Preparar o pendrive e validar a EFI

1. Copie a pasta `EFI` para a partição EFI do pendrive (FAT32), mantendo o `BOOTx64.efi` em `EFI/BOOT/`.
2. Antes de bootar, rode o validador em **cada config** que for usar:
   - No Linux: `EFI/ocvalidate/ocvalidate.linux EFI/OC/config.plist` (há binários para macOS, Windows e Linux em `EFI/ocvalidate/`).
   - Corrija tudo o que ele apontar antes de bootar.
3. Deixe o pendrive plugado durante a instalação e em todos os boots de teste — é a config dele que o OpenCore usa.

### Passo 1 — Fase 1: instalação do macOS

1. Use a config `config_FASE1_Instalacao.plist` (renomeie para `config.plist`).
2. Ela usa `-wegnoegpu` nos boot-args: a RTX fica desligada durante a instalação, e o macOS instala usando o framebuffer básico / iGPU.
3. CSR `0x0A43`, `SecureBootModel` Disabled.
4. Instale o macOS normalmente e complete a primeira inicialização.
5. Depois do primeiro boot, reabilite o `SSDT-GPI0.aml` (`ACPI > Add`, `Enabled=true`) — ele vem desligado temporariamente para o teste da Fase 1, e sem ele o touchpad I2C (VoodooI2C) provavelmente não funciona.
6. Adicione o `SSDT-PNLF.aml` habilitado pelo menos a partir da Fase 2 — sem ele não há controle de brilho/backlight no painel interno.

### Passo 2 — iGPU com WhateverXe (config ativa)

1. Use a config ativa (`config.plist`, igual a `config_WhateverXe_iGPU.plist`). Ela usa o build **WhateverXe-0.8.3-G614JVR** (para eDP de ADL-S/HX); a config `config_WhateverXe_0.8.3_Oficial.plist` usa o WhateverXe oficial 0.8.3 e serve de referência limpa — nunca habilite os dois builds juntos.
2. Boot-args obrigatórios do WhateverXe: `-allow3d -disablegfxfirmware`.
3. Como a BIOS não expõe o DVMT, assume-se **60 MB**: mantenha `-igfxdvmt` e as propriedades de framebuffer em `DeviceProperties > Add > PciRoot(0x0)/Pci(0x2,0x0)` (adicionadas pelo PR #1):
   - `framebuffer-patch-enable = 01000000` (Data)
   - `framebuffer-stolenmem = 0000C003` (Data)
4. CSR `0x803`. **Não** use WhateverGreen junto com o WhateverXe, e **não** use `-wegnoegpu` aqui por enquanto — a RTX fica ligada e visível sem driver (ver pendência em [O que ainda está pendente](#o-que-ainda-está-pendente)).
5. O WhateverXe também exige o pacote **WhateverXe Graphics** instalado no macOS (além do `WhateverXe.kext` no OpenCore) e o **AMFIAnchor** + injector, conforme o README do WhateverXe. Mantenha o AMFI habilitado.
6. Valide: aceleração Metal/OpenGL, vídeo no Safari, brilho do painel interno e saídas externas.

### Passo 3 — Fase 2: NullMoth / RTX 3050 (com monitor externo)

> ⚠️ **Antes de tudo, faça o [passo manual obrigatório do SSDT v6](#passo-manual-obrigatório-ssdt-dgpu-on-v6).** Sem ele, a Fase 2 não deve ser bootada.

1. Use a config `config_FASE2_NullMoth.plist` (renomeie para `config.plist`).
2. **Conecte um monitor externo.** O painel interno é da iGPU; a Fase 2, sem WhateverXe, provavelmente só terá vídeo no monitor externo.
3. Boot-args (após o PR #1): `nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0`, com `gfxrst=4` (porque o WhateverGreen segue habilitado nesta fase). **Nunca** use `nv_disable=1` nem `-wegnoegpu` aqui — os dois escondem a NVIDIA do NullMoth.
4. CSR `0x0A43` e `SecureBootModel` Disabled. O `Kernel > Block` bloqueia `com.apple.iokit.IONDRVSupport` (Strategy `Exclude`) — sem isso, o framebuffer da firmware assume o display 0 no lugar do `NVRMFB`.
5. SMBIOS **iMacPro1,1 só nesta fase** (após o PR #1): o NullMoth pede um modelo com GPU discreta e testou com `iMacPro1,1`. Atenção ao trade-off: `iMacPro1,1` é um desktop, sem tela interna/bateria — pode afetar energia e brilho. Não troque o serial/MLB/UUID/ROM ao trocar o modelo.
6. O `SSDT-dGPU-On` (v6, após o PR #2 + passo manual) e os patches `PEG1._INI→XINI`, `PEG1._PR3→XPR3`, `PEGP._PS3→XPS3` e `PEGP._OFF→XOFF` ficam habilitados só nesta fase. Eles mantêm a RTX energizada no boot — sem eles, o macOS corta a energia dela antes do NullMoth reivindicá-la (ver [Solução de problemas](#solução-de-problemas)).
7. Com a GPU visível no PCI, instale o driver pelo app **1401** (recomendado) ou pelo `install.sh` do fork NullMoth. Depois, confirme com:
   ```bash
   kmutil showloaded --list-only | grep nullmoth
   system_profiler SPDisplaysDataType | head -20
   ```
8. Se houver kernel panic na abertura do display, o primeiro teste é desligar o WhateverGreen e remover o `gfxrst=4`.

### Passo 4 — Ler o DLOG e interpretar o resultado (Fase 2)

O `SSDT-dGPU-On` grava uma telemetria (`DLOG`) num dispositivo `DDBG` visível só no macOS. Para ler:

```bash
ioreg -l -p IODeviceTree | grep -i -A3 DDBG
```

No IORegistryExplorer, procure em `PEG1 → DDBG → _UID`. Se o `DDBG` nem aparecer, o SSDT não carregou ou o `_INI` não rodou no Darwin.

| Bit | Significado |
|---|---|
| `0x0100` | GPU visível no PCI quando o `_INI` rodou (`NVID == 0x10DE`) |
| `0x1000` | GPU visível **só após retry** — o retry do v6 fez diferença |
| `0x0400` | `_PS3` interceptado no Darwin |
| `0x0800` | `_OFF` interceptado no Darwin |
| `0x8000` | **VMD ligado na BIOS — desligue o VMD** |
| `0x2000` | Rename antigo ausente (`XINI`/`XPR3` não existem — o patch não aplicou) |
| `0x40000` | Rename novo ausente (`XPS3`/`XOFF` não existem — o patch novo não aplicou) |
| `0x10000` | `PEGP._STA() == 0` — o EC escondeu a GPU |

Leitura rápida:

- **Sem `0x0100` e com `0x10000`:** a GPU foi escondida pelo EC — problema de modo/BIOS, não do SSDT.
- **Com `0x0100` mas sem `0x1000`:** a GPU já estava visível no `_INI` — o corte acontecia depois, no `_OFF`/`_PS3` que o v6 fecha.
- **Com `0x1000`:** o retry fez diferença.
- **Com `0x2000` ou `0x40000`:** algum rename não aplicou — confira o log do OpenCore (`opencore-*.txt`, patches ACPI) antes de concluir qualquer coisa.
- **Com `0x0400`/`0x0800`:** o macOS tentou cortar a energia depois do boot e o v6 interceptou — é a prova de que o caminho existia.

Confirme a GPU no PCI também com:

```bash
ioreg -l | grep -i -E "PEGP|10DE"
system_profiler SPDisplaysDataType
```

### Passo 5 — O que ainda está pendente

- **Config final combinada (WhateverXe + NullMoth):** ainda não existe. Ela só deve ser criada **depois que cada fase funcionar isolada**: WhateverXe na iGPU/painel interno + NullMoth na RTX, com CSR `0x0A43`, sem WhateverGreen, sem `-wegnoegpu`, e com o ponto AMFIPass × AMFIAnchor a validar (o WhateverXe manda remover o AMFIPass ao migrar para o AMFIAnchor; o NullMoth pede AMFIPass — não dá para afirmar que coexistem sem testar).
- **Áudio:** `alcid=99` está em todas as configs e não é um layout-id documentado para o codec do LOQ (provável ALC257). Identifique o codec e troque pelo layout-id correto do AppleALC; teste com fone e alto-falante.
- **Touchpad:** reabilitar o `SSDT-GPI0.aml` após o primeiro boot da Fase 1 (ver passo 1).
- **Limpeza:** remover os `.DS_Store` commitados e preencher o `.gitignore` (hoje vazio), remover a duplicata `config.txt.plist.txt` e os AMLs/drivers sem uso em nenhuma config.

## Status dos PRs

| PR | Branch | O que faz | Estado |
|---|---|---|---|
| [#1](https://github.com/pp4ppphelipe88/EFI_OC_FOX/pull/1) | `fix/p0-auditoria-efi` | Correções P0 da auditoria: boot-args da Fase 2 (`nvfbheads=4`, `-nvkmsnosmooth`), `Kernel > Block` do `IONDRVSupport`, framebuffer da iGPU na config ativa e SMBIOS `iMacPro1,1` só na Fase 2, com um conjunto SMBIOS novo em todas as configs | Aberto, aguardando revisão/merge |
| [#2](https://github.com/pp4ppphelipe88/EFI_OC_FOX/pull/2) | `fix/ssdt-dgpu-on-v6` | SSDT-dGPU-On v6 (neutraliza `PEGP._PS3`/`_OFF`, retry de ~2 s) + patches novos na Fase 2, empilhado sobre o PR #1 | Aberto, aguardando revisão/merge — **ver o passo manual obrigatório abaixo** |

### Passo manual obrigatório — SSDT-dGPU-On v6

> ⚠️ **Não boote a Fase 2 com o `.aml` v5 + os patches novos.** O v5 não define `_PS3`/`_OFF` na PEGP, e os renomes novos ficariam sem efeito.

O `.aml` na branch do PR #2 **ainda é o v5**: o conector GitHub usado para abrir o PR só transporta texto (UTF-8) e corrompe arquivos binários, então o `SSDT-dGPU-On-v6.aml` não pôde ser enviado por ele. O fonte `.dsl` do v6 está na branch (`EFI/OC/ACPI/SSDT-dGPU-On-v6.dsl`).

Antes de dar merge e bootar, compile o `.dsl` e troque o `.aml` (via git local ou direto na EFI):

```bash
iasl SSDT-dGPU-On-v6.dsl
cp SSDT-dGPU-On-v6.aml EFI/OC/ACPI/SSDT-dGPU-On.aml
```

SHA256 esperado do `SSDT-dGPU-On-v6.aml` gerado:

```text
e5051ed5b105196a8fc26d216f30ecb8f27e2531067ee30ffe7dd32a987ca978
```

Depois de trocar o `.aml`, rode o `ocvalidate` novamente na `config_FASE2_NullMoth.plist` antes de bootar.

## Solução de problemas

### A RTX some no macOS, mas aparece no Windows e no Linux

É o sintoma central deste projeto: a GPU nasce ligada no boot, e o macOS corta a energia dela (via ACPI, `_OFF`/`_PS3` na PEGP) antes do NullMoth reivindicá-la — no Windows/Linux o driver NVIDIA a reivindica na enumeração, então o corte nunca acontece. O SSDT-dGPU-On v6 + os 4 patches da Fase 2 existem para impedir esse corte. Confira, em ordem: VMD desligado na BIOS, DLOG (passo 4), log do OpenCore (`opencore-*.txt`, patches ACPI aplicados?), e se a GPU aparece com `ioreg -l | grep -i -E "PEGP|10DE"`.

### Tela preta no painel interno na Fase 2

Esperado sem a config combinada: o painel interno é da iGPU, e a Fase 2 não carrega o WhateverXe. Teste com monitor externo.

### `ocvalidate` aponta erro

Corrija antes de bootar. Um caso já visto: o comentário do SSDT-dGPU-On não pode conter `~` (caractere ilegal em comentário de `ACPI > Add`).

### Áudio não funciona

`alcid=99` provavelmente está errado para o codec do LOQ. Identifique o codec Realtek e use o layout-id correto do AppleALC.

### Touchpad não funciona

Reabilite o `SSDT-GPI0.aml` (`Enabled=true`) após o primeiro boot da Fase 1 — ele vem desligado temporariamente.

### O boot trava ou dá kernel panic na abertura do display (Fase 2)

Primeiro teste: desligue o WhateverGreen e remova o `gfxrst=4` dos boot-args, e teste de novo.
