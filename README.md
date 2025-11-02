# Sirius Graves - Grave Digging Script

A FiveM grave digging script where players can dig at cemetery locations to find random loot including items, money, and black money. Features skill checks, animations, anti-exploit protection, cooldown system, and Discord webhook logging. Supports both ESX and QBCore frameworks.

## Installation

1. Download and extract the script to your `resources` folder
2. Add `ensure sirius_graves` to your `server.cfg`
3. Configure the script in `config.lua`
4. Set your framework: `Config.Framework = 'esx'` or `Config.Framework = 'qb'`

## Configuration

### Framework Selection
```lua
Config.Framework = 'qb' -- Options: 'qb' or 'esx'
```

### Required Dependencies
- ox_lib
- ox_inventory (for QBCore) or ESX inventory system (for ESX)
- ox_target
- oxmysql

### Key Config Options
- `Config.RequiredItem` - Item needed to dig (default: 'shovel')
- `Config.SkillCheck` - Enable/configure skill checks
- `Config.LootPool` - Configure what items players can find
- `Config.GraveLocations` - Add/remove grave locations
- `Config.Cooldown` - Set cooldown time between digs
- `Config.AntiExploit` - Enable exploit protection
- `Config.DiscordWebhook` - Configure Discord logging

## Features

- ✅ Dual Framework Support (ESX & QBCore)
- ✅ Skill Check System
- ✅ Customizable Loot Pool
- ✅ Cooldown System
- ✅ Anti-Exploit Protection
- ✅ Discord Webhook Logging
- ✅ Multiple Grave Locations
- ✅ Progress Bar & Animations

## Support

For support, visit our [Discord](https://discord.gg/wtynUygeHy)

## License

This script is property of Sirius Scripts. Unauthorized distribution is prohibited.

"# sirius_graves" 
