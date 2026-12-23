class BW_KFBuyMenuSaleList extends KFBuyMenuSaleList;

event Opened(GUIComponent Sender)
{
    local KFLevelRules KFLRules;
    local Mut_BallisticWeapons BWMutator;

    foreach PlayerOwner().DynamicActors(class'KFLevelRules', KFLRules)
        break;

    foreach PlayerOwner().DynamicActors(class'Mut_BallisticWeapons', BWMutator)
        break;

    if (BWMutator != None)
    {
        if (KFLRules != None)
            BWMutator.SetupBWTrader(KFLRules);
    }

    Super.Opened(Sender);
}

function int PopulateBuyables()
{
    local int i;
    local int CurrentIndex;

    CurrentIndex = Super.PopulateBuyables();

    //=========================================================================
    // WILSON-41
    //=========================================================================

    for (i = ForSaleBuyables.Length - 1; i >= 0; i--)
    {
        // Dual Wilson owned: remove the single Wilson from the trader.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_Wilson41_Pickup')
        {
            if (IsInInventory(class'Weapon_Wilson41Dual_Pickup'))
            {
                ForSaleBuyables.Remove(i, 1);
                continue;
            }
        }

        // Single Wilson owned: dual Wilson becomes a half-price upgrade.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_Wilson41Dual_Pickup')
        {
            if (IsInInventory(class'Weapon_Wilson41_Pickup'))
            {
                ForSaleBuyables[i].ItemCost = ForSaleBuyables[i].ItemCost / 2;
                ForSaleBuyables[i].ItemWeight = ForSaleBuyables[i].ItemWeight / 2;
            }
        }
    }

    //=========================================================================
    // M806A2
    //=========================================================================

    for (i = ForSaleBuyables.Length - 1; i >= 0; i--)
    {
        // Dual M806 owned: remove the single M806 from the trader.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_M806Pistol_Pickup')
        {
            if (IsInInventory(class'Weapon_M806DualPistol_Pickup'))
            {
                ForSaleBuyables.Remove(i, 1);
                continue;
            }
        }

        // Single M806 owned: dual M806 becomes a half-price upgrade.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_M806DualPistol_Pickup')
        {
            if (IsInInventory(class'Weapon_M806Pistol_Pickup'))
            {
                ForSaleBuyables[i].ItemCost = ForSaleBuyables[i].ItemCost / 2;
                ForSaleBuyables[i].ItemWeight = ForSaleBuyables[i].ItemWeight / 2;
            }
        }
    }
	
	//=========================================================================
    // MARLIN
    //=========================================================================

    for (i = ForSaleBuyables.Length - 1; i >= 0; i--)
    {
        // Dual Marlin owned: remove the single Marlin from the trader.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_MarlinRifle_Pickup')
        {
            if (IsInInventory(class'Weapon_MarlinDualRifle_Pickup'))
            {
                ForSaleBuyables.Remove(i, 1);
                continue;
            }
        }

        // Single Marlin owned: dual Marlin becomes a half-price upgrade.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_MarlinDualRifle_Pickup')
        {
            if (IsInInventory(class'Weapon_MarlinRifle_Pickup'))
            {
                ForSaleBuyables[i].ItemCost = ForSaleBuyables[i].ItemCost / 2;
                ForSaleBuyables[i].ItemWeight = ForSaleBuyables[i].ItemWeight / 2;
            }
        }
    }
	
	//=========================================================================
    // GRS9
    //=========================================================================

    for (i = ForSaleBuyables.Length - 1; i >= 0; i--)
    {
        // Dual GRS9 owned: remove the single GRS9 from the trader.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_GRS9Pistol_Pickup')
        {
            if (IsInInventory(class'Weapon_GRS9DualPistol_Pickup'))
            {
                ForSaleBuyables.Remove(i, 1);
                continue;
            }
        }

        // Single GRS9 owned: dual GRS9 becomes a half-price upgrade.
        if (ForSaleBuyables[i].ItemPickupClass == class'Weapon_GRS9DualPistol_Pickup')
        {
            if (IsInInventory(class'Weapon_GRS9Pistol_Pickup'))
            {
                ForSaleBuyables[i].ItemCost = ForSaleBuyables[i].ItemCost / 2;
                ForSaleBuyables[i].ItemWeight = ForSaleBuyables[i].ItemWeight / 2;
            }
        }
    }

    //=========================================================================
    // BALLISTIC HAND GRENADES
    //=========================================================================

    for (i = 0; i < ForSaleBuyables.Length; i++)
    {
        if (Class<BallisticHandGrenade>(ForSaleBuyables[i].ItemWeaponClass) != None)
        {
            // Grenades are replenished as equipment, not purchased as weapons.
            ForSaleBuyables[i].ItemCategorie = "Equipment";
            ForSaleBuyables[i].ItemCost = 0;

            // The grenade itself is free; replenishment uses the shared ammo price.
            if (ForSaleBuyables[i].ItemPickupClass != None)
            {
                ForSaleBuyables[i].ItemAmmoCost = ForSaleBuyables[i].ItemPickupClass.default.AmmoCost;
                ForSaleBuyables[i].ItemFillAmmoCost = ForSaleBuyables[i].ItemAmmoCost;
            }
        }
    }

    return ForSaleBuyables.Length;
}

defaultproperties
{
}