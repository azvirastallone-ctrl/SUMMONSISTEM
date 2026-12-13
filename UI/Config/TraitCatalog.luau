-- GACHA LEGENDS - ENCHANTMENT TRAIT CATALOG
-- ReplicatedStorage > GachaLegendsUI > Config > TraitCatalog
--
-- Board-derived reference values for display only.
-- Do not use this file for gameplay calculations or reroll rewards until
-- the final ranges, currency, stacking and eligibility rules are approved.

local TraitCatalog = {}

TraitCatalog.LegendaryPity = 350
TraitCatalog.CurrencyStatus = "UNCONFIRMED"

TraitCatalog.Traits = {
    {Name = "Power Up", Effect = "+4% to +6% damage"},
    {Name = "Swift Mind", Effect = "-4% to -6% cooldown"},
    {Name = "Reach", Effect = "-5% to +8% range"},
    {Name = "Iron Skin", Effect = "-5% to +7% defense"},
    {Name = "Sharpened Edge", Effect = "+8% to +12% critical damage"},
    {Name = "Keen Eye", Effect = "+4% to +6% critical chance"},
    {Name = "Ruthless Force", Effect = "+10% damage"},
    {Name = "Arcane Clarity", Effect = "-10% cooldown"},
    {Name = "Sniper", Effect = "+12% range"},
    {Name = "Steel Body", Effect = "+10% defense"},
    {Name = "Predator's Strike", Effect = "+15% critical damage"},
    {Name = "Lucky Star", Effect = "+9% critical chance"},
    {Name = "Chi Stream", Effect = "+10% energy recharge"},
    {Name = "Focused Warrior", Effect = "+10% damage / +10% defense / +15% health"},
    {Name = "Critical Pulse", Effect = "+9% critical chance / +15% critical damage"},
    {Name = "Caster", Effect = "-15% cooldown / +10% energy recharge"},
    {Name = "Toxic Soul", Effect = "+15% damage over time / +10% defense penetration"},
    {Name = "Ghost Step", Effect = "+15% dodge / +15% speed"},
    {Name = "Hawkeye", Effect = "+15% range / +15% damage"},
    {Name = "Altruist's Touch", Effect = "+15% healing / +15% defense / +20% health"},
    {Name = "Soul Burner", Effect = "+20% damage over time / +15% defense penetration / +15% damage"},
    {Name = "Time Reaver", Effect = "-20% cooldown / +15% energy recharge / +15% critical chance"},
    {Name = "Divine Pulse", Effect = "+25% healing"},
}

return TraitCatalog
