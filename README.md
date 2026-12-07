# Bjorn Bridge

Resource que conecta os scripts da [Bjorn Store](https://bjorn-development.tebex.store/) às frameworks, inventários e notificações do seu servidor.

## 📌 Instalação

1. [Baixe a última versão](https://github.com/Andrade001/BjornBridge/releases) e coloque a pasta `BjornBridge` em `resources`.
2. No `server.cfg`, adicione `ensure BjornBridge` depois da framework, do inventário e do notify, e **antes** de qualquer script da loja.
3. **vRP, vRPex ou Creative:** no `fxmanifest.lua`, descomente a linha `"@vrp/lib/utils.lua"`.
4. Configure o `config.lua`. A framework precisa ser definida manualmente (não há detecção automática).

Guia completo e API: [docs.bjornstore.com.br/bjornbridge/installation](https://docs.bjornstore.com.br/bjornbridge/installation)

## ⚙️ Frameworks suportadas

- vRP / vRPex
- Creative (V5, V6, Network e Enchanted)
- ESX
- QBCore
- Qbox
- tNet

## 🎒 Inventários suportados

- Padrão da framework
- ox_inventory
- qs-inventory
- ps-inventory
- codem-inventory
- core_inventory
- ak47_inventory
- origen_inventory
- tgiann-inventory
- jaksam_inventory

## 🔔 Notificações suportadas

- Padrão da framework
- ox_lib
- okokNotify
- mythic_notify
- codem-notification
- 17mov
- gs-notify
- Nativa do GTA
- Personalizada (`custom`)

## 🌐 Idiomas

Português (`br`), inglês (`en`) e espanhol (`es`).

## 🔗 Links

- Documentação: https://docs.bjornstore.com.br/bjornbridge/installation
- Loja: https://bjorn-development.tebex.store/
- Discord: https://discord.gg/PJRRHQtavX
