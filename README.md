# Bjorn Bridge

Resource that connects [Bjorn Store](https://bjorn-development.tebex.store/) scripts to your server's frameworks, inventories and notifications.

## 📌 Installation

1. [Download the latest release](https://github.com/Andrade001/BjornBridge/releases) and put the `BjornBridge` folder in `resources`.
2. In `server.cfg`, add `ensure BjornBridge` after your framework, inventory and notify, and **before** any store script.
3. **vRP, vRPex or Creative:** in `fxmanifest.lua`, uncomment the `"@vrp/lib/utils.lua"` line.
4. Set up `config.lua`. The framework must be set manually (there is no auto-detect).

Full guide and API: [docs.bjornstore.com.br](https://docs.bjornstore.com.br/bjornbridge/installation)

## ⚙️ Supported frameworks

- vRP / vRPex
- Creative (V5, V6, Network and Enchanted)
- ESX
- QBCore
- Qbox
- tNet

## 🎒 Supported inventories

- Framework default
- ox_inventory
- qs-inventory
- ps-inventory
- codem-inventory
- core_inventory
- ak47_inventory
- origen_inventory
- tgiann-inventory
- jaksam_inventory

## 🔔 Supported notifications

- Framework default
- ox_lib
- okokNotify
- mythic_notify
- codem-notification
- 17mov
- gs-notify
- Native GTA notification
- Custom (`custom`)

## 🌐 Languages

Portuguese (`br`), English (`en`) and Spanish (`es`).

## 🔗 Links

- Documentation: https://docs.bjornstore.com.br/bjornbridge/installation
- Store: https://bjorn-development.tebex.store/
- Discord: https://discord.gg/PJRRHQtavX
