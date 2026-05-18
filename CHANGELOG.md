````markdown name=CHANGELOG.md
# Red Zone - Changelog

## [1.0.0] - 2026-05-18

### Added
- Initial release of realistic Red Zone system
- 4 unique Red Zones with progressive difficulty
- Radiation damage system with protective gear
- Hazmat suit mechanics with time-based protection
- Dynamic enemy AI spawning system
- Loot box system with randomized rewards
- Realistic visual effects (screen distortion, vignette)
- Geiger counter audio feedback
- Warning system for zone proximity
- Survival mechanics (optional hunger/thirst)
- Server-side logging and statistics
- 4 difficulty levels (Easy, Normal, Hard, Extreme)
- Comprehensive admin commands
- Export functions for integration
- Full documentation

### Features
- Zone-based radiation progression
- Armor provides 40% radiation reduction
- Hazmat suits provide 70% radiation reduction
- Enemy combat with customizable AI
- Weapon variety in loot drops
- Cash rewards ($500-$8000 per zone)
- Item collection and inventory management
- GPS navigation with blips
- Real-time radiation level tracking

### Mechanics
- Radiation damage ticks every 2 seconds
- Overdose protection system
- Enemy spawning based on zone difficulty
- Loot respawn timers
- Protective gear duration tracking
- Difficulty scaling for rewards and damage

---

## Planned Features for v1.1

- [ ] Leaderboards (kills, earnings, zones completed)
- [ ] Daily/Weekly challenges with bonus rewards
- [ ] Vehicle damage and environmental hazards
- [ ] Advanced AI pathfinding
- [ ] Co-op zone sharing
- [ ] Weather-based zone effects
- [ ] Boss enemies with special loot
- [ ] Radiation sickness status effect
- [ ] Enhanced particle effects
- [ ] Voice notifications

## Planned Features for v2.0

- [ ] Gang-based territorial control of zones
- [ ] Zone events (earthquakes, explosions)
- [ ] Underground tunnel systems
- [ ] Advanced base building mechanics
- [ ] Faction wars in zones
- [ ] Crafting system for hazmat upgrades
- [ ] Radiation mutations/evolution system
- [ ] Underground economy
- [ ] Player-owned safe houses in zones
- [ ] Dynamic weather conditions

---

## Known Issues

- None reported at this time

## Bug Fixes

- N/A (Initial Release)

## Performance Optimizations

- Event-based damage system
- Efficient entity spawning
- Network-optimized logging

## Dependencies

- QBCore or QBX Framework
- FiveM Server Build 1859+

## Configuration Changes

### New in 1.0.0
- All configuration options available
- Full customization support
- Difficulty scaling system

---

## Installation Notes

1. Copy RedZone folder to resources
2. Add `ensure RedZone` to server.cfg
3. Add hazmat_suit item to qb-core items
4. Restart server
5. Use admin commands to test

## Upgrade Notes

N/A - Initial Release

## Credits

- Development: lilkerry
- Framework: QBCore/QBX
- FiveM Community

## Version History

| Version | Date | Status | Notes |
|---------|------|--------|-------|
| 1.0.0 | 2026-05-18 | ✅ Active | Initial Release |

---

**For bugs, features, or questions, please submit an issue or contact support.**
