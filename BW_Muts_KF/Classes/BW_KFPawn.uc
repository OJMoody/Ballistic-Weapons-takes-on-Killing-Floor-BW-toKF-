class BW_KFPawn extends KFHumanPawn;

var class<BallisticHandGrenade> DefaultGrenadeClass;
var class<BallisticHandGrenade> PendingGrenadeClass;

var bool bStartingCamosPending;

replication
{
    reliable if (Role < ROLE_Authority)
        ServerSelectGrenadeClass;

    reliable if (Role == ROLE_Authority)
        ClientStartWeaponSwitch;
}

simulated exec function ToggleFlashlight()
{
    local Inventory Inv;
    local BallisticWeapon BWWeap;
    local BW_KFPlayerController BWPC;
    local int BestPriority;

    if (Controller == None || PendingWeapon != None)
        return;

    // Dark Star: use the flashlight key to activate Devil Within.
    if (Weapon != None
        && Weapon.Class == class'BW_WD002_KF.Weapon_RSDarkStar_Main')
    {
        BWPC = BW_KFPlayerController(Controller);

        if (BWPC != None)
            BWPC.ServerActivateDevilWithin();

        return;
    }

    // If the current weapon has a laser, toggle it normally.
    BWWeap = BallisticWeapon(Weapon);

    if (BWWeap != None && BWWeap.HandleFlashlightToggle())
        return;

    // Find another owned weapon with a laser.
    BestPriority = -1;
    BWWeap = None;

    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (BallisticWeapon(Inv) != None &&
            BallisticWeapon(Inv) != Weapon &&
            BallisticWeapon(Inv).bHasLaser &&
            BallisticWeapon(Inv).Priority > BestPriority)
        {
            BWWeap = BallisticWeapon(Inv);
            BestPriority = BWWeap.Priority;
        }
    }

    if (BWWeap == None || !BWWeap.bHasLaser)
        return;

    // Activate the laser after the weapon finishes bringing up.
    BWWeap.bPendingLaserToggle = true;

    PendingWeapon = BWWeap;

    if (Weapon != None)
        Weapon.PutDown();
    else
        ChangedWeapon();
}


//=============================================================================
// SLOT MEMORY - INVENTORY RESTORE
//=============================================================================

function bool AddInventory(Inventory NewItem)
{
    local BallisticWeapon BW;
    local BW_KFPlayerController BWPC;
    local BW_PlayerReplicationInfo BWPRI;
    local byte SavedGroup;

    if (NewItem == None)
        return false;

    if (!Super.AddInventory(NewItem))
        return false;

    if (Role != ROLE_Authority)
        return true;

    BW = BallisticWeapon(NewItem);

    if (BW == None)
        return true;

    // Exclude equipment and grenades.
    if (BallisticHandGrenade(BW) != None
        || BW.Class == class'BW_WD000_KF.Tool_ICIS25_Main'
        || BW.Class == class'BW_WD000_KF.Tool_WD200_Main')
        return true;

    BWPC = BW_KFPlayerController(Controller);

    if (BWPC == None)
        return true;

    // Standard mode.
    if (BWPC.SlotMemoryMode == 0)
        return true;

    // Session - Last Saved.
    if (BWPC.SlotMemoryMode == 1)
    {
        BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

        if (BWPRI != None
            && BWPRI.GetSlotMemory(string(BW.Class.Name), SavedGroup))
        {
            BW.InventoryGroup = Clamp(SavedGroup, 1, 5);
        }

        return true;
    }

    // Global - Last Saved.
    if (BWPC.SlotMemoryMode == 2)
    {
        if (BWPC.GetGlobalSlotMemory(
            string(BW.Class.Name),
            SavedGroup))
        {
            BW.InventoryGroup = Clamp(SavedGroup, 1, 5);
        }
    }

    return true;
}


//=============================================================================
// STARTING INVENTORY CAMOS
//=============================================================================

function ApplyStartingInventoryCamos()
{
    local Inventory Inv;
    local BallisticWeapon BW;
    local BW_KFPlayerController BWPC;
    local byte CamoIndex;
    local byte RandomMode;

    if (Role != ROLE_Authority)
        return;

    BWPC = BW_KFPlayerController(Controller);

    if (BWPC == None || !BWPC.bServerCamoPreferencesReady)
    {
        bStartingCamosPending = true;
        return;
    }

    bStartingCamosPending = false;

    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        BW = BallisticWeapon(Inv);

        if (BW == None || !BW.bHasCamos)
            continue;

        if (!BWPC.GetServerWeaponCamoPreference(string(BW.Class.Name), CamoIndex, RandomMode))
            continue;

        if (RandomMode != 0)
            BW.SelectRandomCamo();
        else
            BW.ServerSetCamo(CamoIndex, false);
    }
}


//=============================================================================
// SERVER BUY WEAPON
//=============================================================================

function ServerBuyWeapon(Class<Weapon> WClass, float ItemWeight)
{
    local Inventory I, J;
    local float Price;
    local bool bIsDualWeapon, bHasDual9mms, bHasDualHCs, bHasDualRevolvers;
    local BW_KFPlayerController BWPC;
    local byte CamoIndex;
    local byte RandomMode;

    if (!CanBuyNow() || Class<KFWeapon>(WClass) == None || Class<KFWeaponPickup>(WClass.Default.PickupClass) == None)
        return;

    //=========================================================================
    // CAMO PREFERENCE SYNCHRONISATION CHECK
    //=========================================================================

    BWPC = BW_KFPlayerController(Controller);

    if (BWPC != None && !BWPC.bServerCamoPreferencesReady)
    {
        SetTraderUpdate();
        return;
    }

    if (Class<KFWeapon>(WClass).Default.AppID > 0 && Class<KFWeapon>(WClass).Default.UnlockedByAchievement != -1)
    {
        if (KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements) == None ||
            (!KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements).PlayerOwnsWeaponDLC(Class<KFWeapon>(WClass).Default.AppID) &&
            KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements).Achievements[Class<KFWeapon>(WClass).Default.UnlockedByAchievement].bCompleted != 1))
        {
            return;
        }
    }
    else if (Class<KFWeapon>(WClass).Default.AppID > 0)
    {
        if (KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements) == None ||
            !KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements).PlayerOwnsWeaponDLC(Class<KFWeapon>(WClass).Default.AppID))
        {
            return;
        }
    }
    else if (Class<KFWeapon>(WClass).Default.UnlockedByAchievement != -1)
    {
        if (KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements) == None ||
            KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements).Achievements[Class<KFWeapon>(WClass).Default.UnlockedByAchievement].bCompleted != 1)
        {
            return;
        }
    }

    Price = class<KFWeaponPickup>(WClass.Default.PickupClass).Default.Cost;

    if (KFPlayerReplicationInfo(PlayerReplicationInfo).ClientVeteranSkill != None)
    {
        Price *= KFPlayerReplicationInfo(PlayerReplicationInfo).ClientVeteranSkill.static.GetCostScaling(KFPlayerReplicationInfo(PlayerReplicationInfo), WClass.Default.PickupClass);
    }

    for (I = Inventory; I != None; I = I.Inventory)
    {
        if (I.Class == WClass)
            return;

        //=========================================================================
        // WILSON-41 SINGLE / DUAL EXCLUSION
        //=========================================================================

        if (WClass == class'Weapon_Wilson41_Main' && I.Class == class'Weapon_Wilson41Dual_Main')
            return;

        if (I.Class == class'Dualies')
        {
            bHasDual9mms = true;
        }
        else if (I.Class == class'DualDeagle' || I.Class == class'GoldenDualDeagle')
        {
            bHasDualHCs = true;
        }
        else if (I.Class == class'Dual44Magnum')
        {
            bHasDualRevolvers = true;
        }
    }

    if (WClass == class'DualDeagle')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'Deagle')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
        bHasDualHCs = true;
    }

    if (WClass == class'GoldenDualDeagle')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'GoldenDeagle')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
        bHasDualHCs = true;
    }

    if (WClass == class'Dual44Magnum')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'Magnum44Pistol')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
        bHasDualRevolvers = true;
    }

    if (WClass == class'DualMK23Pistol')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'MK23Pistol')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
    }

    if (WClass == class'DualFlareRevolver')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'FlareRevolver')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
    }

    //=========================================================================
    // WILSON-41 DUAL
    //=========================================================================

    if (WClass == class'Weapon_Wilson41Dual_Main')
    {
        for (J = Inventory; J != None; J = J.Inventory)
        {
            if (J.Class == class'Weapon_Wilson41_Main')
            {
                Price = Price / 2;
                break;
            }
        }

        bIsDualWeapon = true;
    }

    bIsDualWeapon = bIsDualWeapon || WClass == class'Dualies';

    if (!CanCarry(ItemWeight))
        return;

    if (PlayerReplicationInfo.Score < Price)
        return;

    I = Spawn(WClass);

    if (I != None)
    {
        if (KFGameType(Level.Game) != None)
        {
            KFGameType(Level.Game).WeaponSpawned(I);
        }

        KFWeapon(I).UpdateMagCapacity(PlayerReplicationInfo);
        KFWeapon(I).FillToInitialAmmo();
        KFWeapon(I).SellValue = Price * 0.75;

        //=========================================================================
        // APPLY SAVED CAMO PREFERENCE
        //=========================================================================

        if (BallisticWeapon(I) != None)
        {
            if (BWPC != None && BWPC.GetServerWeaponCamoPreference(string(WClass.Name), CamoIndex, RandomMode))
            {
                if (RandomMode != 0)
                    BallisticWeapon(I).SelectRandomCamo();
                else
                    BallisticWeapon(I).ServerSetCamo(CamoIndex, false);
            }
        }

        I.GiveTo(self);
        PlayerReplicationInfo.Score -= Price;

        if (bIsDualWeapon)
        {
            if (KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements) != None)
            {
                KFSteamStatsAndAchievements(PlayerReplicationInfo.SteamStatsAndAchievements).OnDualsAddedToInventory(bHasDual9mms, bHasDualHCs, bHasDualRevolvers);
            }
        }

        ClientForceChangeWeapon(I);
    }

    SetTraderUpdate();
}

simulated exec function QuickHeal()
{
	local Tool_ICIS25_Main S;
	local Inventory I;
	local byte C;

	if (Health >= HealthMax)
		return;

	for (I = Inventory; I != None && C++ < 250; I = I.Inventory)
	{
		S = Tool_ICIS25_Main(I);

		if (S != None)
			break;
	}

	if (S == None)
		return;

	if (S.ChargeBar() < 0.95)
		return;

	bIsQuickHealing = 1;

	if (Weapon == None)
	{
		PendingWeapon = S;
		ChangedWeapon();
	}
	else if (Weapon != S)
	{
		PendingWeapon = S;
		Weapon.PutDown();
	}
	else
	{
		bIsQuickHealing = 0;
		S.HackClientStartFire();
	}
}

simulated function ChangedWeapon()
{
    local BallisticWeapon BWWeap;
    local BallisticWeapon PreviousBWWeap;

    PreviousBWWeap = BallisticWeapon(Weapon);

    Super.ChangedWeapon();

    if (PreviousBWWeap != None)
        PreviousBWWeap.bTorchEnabled = false;

    BWWeap = BallisticWeapon(Weapon);

    if (BWWeap != None && BWWeap.bHasLaser)
        BWWeap.bTorchEnabled = true;
}

simulated function ClientStartWeaponSwitch(Weapon NewWeapon)
{
    local BallisticHandGrenade Grenade;

    if ((Role == ROLE_Authority && Level.NetMode != NM_Standalone) || NewWeapon == None || Weapon == None)
		return;
		
    if (PendingWeapon != None || NewWeapon == Weapon)
        return;

    Grenade = BallisticHandGrenade(Weapon);

    if (Grenade != None)
        Grenade.bSkipGrenadePutDown = true;

    PendingWeapon = NewWeapon;
    Weapon.PutDown();
}


//=============================================================================
// GRENADE TYPE REPLACEMENT
//=============================================================================

function InitializeGrenadeAmmo(BallisticHandGrenade Grenade)
{
    local int i;

    if (Role != ROLE_Authority || Grenade == None)
        return;

    for (i = 0; i < 2; i++)
    {
        if (Grenade.FireModeClass[i] != None
            && Grenade.FireModeClass[i].default.AmmoClass != None)
        {
            Grenade.GiveAmmo(i, None, true);
        }
    }
}

function ServerSelectGrenadeClass(class<BallisticHandGrenade> NewGrenadeClass)
{
    local Inventory Inv;
    local BallisticHandGrenade OldGrenade, NewGrenade;
    local Ammunition OldAmmo, NewAmmo;
    local int SavedAmmo;
    local bool bWasEquipped;

    if (Role != ROLE_Authority || !CanBuyNow())
        return;

    if (NewGrenadeClass == None)
        return;

    if (!IsGrenadeClassAllowed(NewGrenadeClass))
        return;

    // Find the existing grenade.
    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        OldGrenade = BallisticHandGrenade(Inv);

        if (OldGrenade != None)
            break;
    }

    if (OldGrenade == None)
        return;

    if (OldGrenade.Class == NewGrenadeClass)
        return;

    OldAmmo = OldGrenade.GetGrenadeAmmo();

    if (OldAmmo == None)
        return;

    SavedAmmo = Min(5, OldAmmo.AmmoAmount);
    bWasEquipped = (Weapon == OldGrenade);

    // Create and initialize the replacement.
    NewGrenade = Spawn(NewGrenadeClass);

    if (NewGrenade == None)
        return;

    NewGrenade.GiveTo(Self);

    InitializeGrenadeAmmo(NewGrenade);

    if (NewGrenade.Owner != Self)
    {
        NewGrenade.Destroy();
        return;
    }

    NewAmmo = NewGrenade.GetGrenadeAmmo();

    if (NewAmmo == None)
    {
        NewGrenade.Destroy();
        return;
    }

    // Replace the initial ammo amount with the saved amount.
    NewAmmo.AmmoAmount = SavedAmmo;

    // Clear references to the grenade being removed.
    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (Weapon(Inv) != None && Weapon(Inv).OldWeapon == OldGrenade)
            Weapon(Inv).OldWeapon = None;
    }

    // Remove the old grenade through the normal inventory path.
    OldGrenade.Destroy();

    // If the grenade was equipped, force the replacement to be selected.
    if (bWasEquipped && NewAmmo.AmmoAmount > 0)
        ClientForceChangeWeapon(NewGrenade);
}


//=============================================================================
// SERVER SELL WEAPON
//=============================================================================

function ServerSellWeapon( Class<Weapon> WClass )
{
	local Inventory I;
	local Single NewSingle;
	local Deagle NewDeagle;
	local Magnum44Pistol New44Magnum;
	local MK23Pistol NewMK23;
	local FlareRevolver NewFlare;
	local Weapon_M806Pistol_Main NewM806;
	local Weapon_Wilson41_Main NewWilson41;
	local int NewM806Ammo;
	local int NewM806MagAmmo;
	local int NewWilsonAmmo;
	local int NewWilsonAltAmmo;
	local int NewWilsonMagAmmo;
	local float Price;
	local Weapon_MarlinRifle_Main NewMarlin;
	local int NewMarlinAmmo;
	local int NewMarlinMagAmmo;
	local byte SavedM806Camo;
	local BW_PlayerReplicationInfo BWPRI;

	if ( !CanBuyNow() || Class<KFWeapon>(WClass) == none || Class<KFWeaponPickup>(WClass.Default.PickupClass) == none )
	{
		SetTraderUpdate();
		Return;
	}

	for ( I = Inventory; I != none; I = I.Inventory )
	{
		if ( I.Class == WClass )
		{
			if ( KFWeapon(I) != none && KFWeapon(I).SellValue != -1 )
			{
				Price = KFWeapon(I).SellValue;
			}
			else
			{
				Price = int(class<KFWeaponPickup>(WClass.default.PickupClass).default.Cost * 0.75);

				if ( KFPlayerReplicationInfo(PlayerReplicationInfo).ClientVeteranSkill != none )
				{
					Price *= KFPlayerReplicationInfo(PlayerReplicationInfo).ClientVeteranSkill.static.GetCostScaling(KFPlayerReplicationInfo(PlayerReplicationInfo), WClass.Default.PickupClass);
				}
			}

			//=========================================================================
			// VANILLA DUALIES
			//=========================================================================

			if ( Dualies(I) != none && DualDeagle(I) == none && Dual44Magnum(I) == none
				&& DualMK23Pistol(I) == none && DualFlareRevolver(I) == none )
			{
				NewSingle = Spawn(class'Single');

				if ( NewSingle != none )
					NewSingle.GiveTo(self);
			}

			if ( DualDeagle(I) != none )
			{
				if ( GoldenDualDeagle(I) != none )
					NewDeagle = Spawn(class'GoldenDeagle');
				else
					NewDeagle = Spawn(class'Deagle');

				NewDeagle.GiveTo(self);
				Price = Price / 2;
				NewDeagle.SellValue = Price;
			}

			if ( Dual44Magnum(I) != none )
			{
				New44Magnum = Spawn(class'Magnum44Pistol');
				New44Magnum.GiveTo(self);
				Price = Price / 2;
				New44Magnum.SellValue = Price;
			}

			if ( DualMK23Pistol(I) != none )
			{
				NewMK23 = Spawn(class'MK23Pistol');
				NewMK23.GiveTo(self);
				Price = Price / 2;
				NewMK23.SellValue = Price;
			}

			if ( DualFlareRevolver(I) != none )
			{
				NewFlare = Spawn(class'FlareRevolver');
				NewFlare.GiveTo(self);
				Price = Price / 2;
				NewFlare.SellValue = Price;
			}

			//=========================================================================
			// M806 DUAL
			//=========================================================================

			if (Weapon_M806DualPistol_Main(I) != None)
			{
				// Preserve the dual weapon's actual camo.
				SavedM806Camo = Weapon_M806DualPistol_Main(I).CurrentCamo;

				NewM806Ammo = Weapon_M806DualPistol_Main(I).AmmoAmount(0) / 2;
				NewM806MagAmmo = Weapon_M806DualPistol_Main(I).MagAmmoRemaining / 2;

				Price = Price / 2;

				if (I == Weapon || I == PendingWeapon)
					ClientCurrentWeaponSold();

				PlayerReplicationInfo.Score += Price;

				I.Destroyed();
				I.Destroy();

				NewM806 = Spawn(class'Weapon_M806Pistol_Main');

				if (NewM806 != None)
				{
					NewM806.GiveTo(self);

					NewM806.AddAmmo(NewM806Ammo - NewM806.AmmoAmount(0), 0);
					NewM806.MagAmmoRemaining = NewM806MagAmmo;
					NewM806.SellValue = Price;

					// Restore the dual weapon's actual camo on the new single.
					NewM806.RestorePickupCamo(SavedM806Camo);

					// Update the single M806's saved Atelier preference.
					BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

					if (BWPRI != None)
					{
						BWPRI.QueueWeaponCamoPreferenceUpdate(
							"Weapon_M806Pistol_Main",
							SavedM806Camo
						);
					}
				}

				SetTraderUpdate();

				if (KFGameType(Level.Game) != None)
					KFGameType(Level.Game).WeaponDestroyed(WClass);

				return;
			}

			//=========================================================================
			// WILSON-41 DUAL
			//=========================================================================

			if ( Weapon_Wilson41Dual_Main(I) != none )
			{
				NewWilsonAmmo = Weapon_Wilson41Dual_Main(I).AmmoAmount(0) / 2;
				NewWilsonAltAmmo = Weapon_Wilson41Dual_Main(I).AmmoAmount(1) / 2;
				NewWilsonMagAmmo = Weapon_Wilson41Dual_Main(I).MagAmmoRemaining / 2;

				Price = Price / 2;

				if ( I == Weapon || I == PendingWeapon )
					ClientCurrentWeaponSold();

				PlayerReplicationInfo.Score += Price;

				I.Destroyed();
				I.Destroy();

				NewWilson41 = Spawn(class'Weapon_Wilson41_Main');

				if ( NewWilson41 != none )
				{
					NewWilson41.GiveTo(self);

					NewWilson41.AddAmmo(NewWilsonAmmo - NewWilson41.AmmoAmount(0), 0);
					NewWilson41.AddAmmo(NewWilsonAltAmmo - NewWilson41.AmmoAmount(1), 1);
					NewWilson41.MagAmmoRemaining = NewWilsonMagAmmo;
					NewWilson41.AltAmmoLoaded = 1;
					NewWilson41.SellValue = Price;
				}

				SetTraderUpdate();

				if ( KFGameType(Level.Game) != none )
					KFGameType(Level.Game).WeaponDestroyed(WClass);

				return;
			}

			//=========================================================================
			// MARLIN DUAL
			//=========================================================================

			if (Weapon_MarlinDualRifle_Main(I) != None)
			{
				NewMarlinAmmo = Weapon_MarlinDualRifle_Main(I).AmmoAmount(0) / 2;
				NewMarlinMagAmmo = Weapon_MarlinDualRifle_Main(I).MagAmmoRemaining / 2;

				Price = Price / 2;

				if (I == Weapon || I == PendingWeapon)
					ClientCurrentWeaponSold();

				PlayerReplicationInfo.Score += Price;

				I.Destroyed();
				I.Destroy();

				NewMarlin = Spawn(class'BW_WD002_KF.Weapon_MarlinRifle_Main');

				if (NewMarlin != None)
				{
					NewMarlin.GiveTo(self);

					NewMarlin.AddAmmo(NewMarlinAmmo - NewMarlin.AmmoAmount(0), 0);
					NewMarlin.MagAmmoRemaining = NewMarlinMagAmmo;
					NewMarlin.SellValue = Price;
				}

				SetTraderUpdate();

				if (KFGameType(Level.Game) != None)
					KFGameType(Level.Game).WeaponDestroyed(WClass);

				return;
			}

			//=========================================================================
			// FINISH NORMAL SALE
			//=========================================================================

			if ( I == Weapon || I == PendingWeapon )
				ClientCurrentWeaponSold();

			PlayerReplicationInfo.Score += Price;

			I.Destroyed();
			I.Destroy();

			SetTraderUpdate();

			if ( KFGameType(Level.Game) != none )
			{
				KFGameType(Level.Game).WeaponDestroyed(WClass);
			}

			return;
		}
	}
}

exec function SwitchToLastWeapon()
{
    local BallisticHandGrenade LastGrenade;
    local Inventory Inv;
    local Weapon FallbackWeapon;
    local bool bNeedFallback;

    if (Weapon == None)
        return;

    LastGrenade = BallisticHandGrenade(Weapon);

    bNeedFallback = (Weapon.OldWeapon == None);

    if (LastGrenade != None && LastGrenade.bRequireAmmoToSelect
        && LastGrenade.AmmoAmount(0) <= 0)
    {
        bNeedFallback = true;
    }

    if (!bNeedFallback)
    {
        Super.SwitchToLastWeapon();
        return;
    }

    // Prefer the A909 melee weapon.
    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        FallbackWeapon = Weapon(Inv);

        if (FallbackWeapon != None && FallbackWeapon != Weapon
            && FallbackWeapon.Class == class'BW_WD001_KF.Weapon_A909Blades_Main')
            break;

        FallbackWeapon = None;
    }

    // Otherwise, choose another owned non-grenade weapon.
    if (FallbackWeapon == None)
    {
        for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
        {
            FallbackWeapon = Weapon(Inv);

            if (FallbackWeapon != None && FallbackWeapon != Weapon
                && BallisticHandGrenade(FallbackWeapon) == None)
                break;

            FallbackWeapon = None;
        }
    }

    if (FallbackWeapon != None)
        ClientStartWeaponSwitch(FallbackWeapon);
}

function ThrowGrenade()
{
    local Inventory Inv;
    local BallisticHandGrenade Grenade;
    local Weapon PreviousWeapon;

    if (Weapon == None || PendingWeapon != None)
        return;

    // If a grenade is already equipped, toggle it away.
    Grenade = BallisticHandGrenade(Weapon);

    if (Grenade != None)
    {
        // Never interrupt an active grenade throw.
        if (Grenade.bGrenadeCharging || Grenade.bGrenadeThrowPending || Grenade.bGrenadeReleased)
            return;

        // Prefer the weapon previously held before the grenade.
        PreviousWeapon = Grenade.OldWeapon;

        // If no previous weapon was recorded, find another owned weapon.
        if (PreviousWeapon == None || PreviousWeapon == Weapon)
        {
            for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
            {
                PreviousWeapon = Weapon(Inv);

                if (PreviousWeapon != None && PreviousWeapon != Weapon)
                    break;
            }
        }

        if (PreviousWeapon == None || PreviousWeapon == Weapon)
            return;

        PendingWeapon = PreviousWeapon;
        Weapon.PutDown();
        return;
    }

    // Find the player's owned grenade, regardless of its specific class.
    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        Grenade = BallisticHandGrenade(Inv);

        if (Grenade != None && Grenade.AmmoAmount(0) > 0)
            break;
    }

    if (Grenade == None)
        return;

    PendingWeapon = Grenade;
    Weapon.PutDown();
}

function AddDefaultInventory()
{
    local Inventory Inv;
    local BallisticHandGrenade Grenade;
    local KFPlayerReplicationInfo PlayerKFPRI;

    PlayerKFPRI = KFPlayerReplicationInfo(PlayerReplicationInfo);

    DefaultGrenadeClass = class'BW_WD000_KF.Utility_NRP57Grenade_Main';

    if (PlayerKFPRI != None)
    {
        if (PlayerKFPRI.ClientVeteranSkill == class'KFVetBerserker')
            DefaultGrenadeClass = class'BW_WD000_KF.Utility_T10Grenade_Main';
        else if (PlayerKFPRI.ClientVeteranSkill == class'KFVetFirebug')
            DefaultGrenadeClass = class'BW_WD000_KF.Utility_FP7Grenade_Main';
        else if (PlayerKFPRI.ClientVeteranSkill == class'KFVetFieldMedic')
            DefaultGrenadeClass = class'BW_WD000_KF.Utility_G28Aerosol_Main';
    }

    // Fall back to NRP57 if the selected grenade is unavailable.
    if (!IsGrenadeClassAllowed(DefaultGrenadeClass))
        DefaultGrenadeClass = class'BW_WD000_KF.Utility_NRP57Grenade_Main';

    RequiredEquipment[2] = string(DefaultGrenadeClass);

    Super.AddDefaultInventory();
	
	// Apply the saved Atelier camo preferences to starting weapons.
	ApplyStartingInventoryCamos();

    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        Grenade = BallisticHandGrenade(Inv);

        if (Grenade != None)
            InitializeGrenadeAmmo(Grenade);
    }
}

function bool IsGrenadeClassAllowed(class<BallisticHandGrenade> GrenadeClass)
{
    local Mut_BallisticWeapons BWMutator;

    if (GrenadeClass == None)
        return false;

    foreach DynamicActors(class'Mut_BallisticWeapons', BWMutator)
        return BWMutator.IsGrenadeClassAllowed(GrenadeClass);

    return true;
}

function bool ServerBuyAmmo(Class<Ammunition> AClass, bool bOnlyClip)
{
    local Inventory Inv;
    local BallisticHandGrenade Grenade;
    local Ammunition GrenadeAmmo;
    local class<KFWeaponPickup> GrenadePickupClass;
    local KFPlayerReplicationInfo KFPRI;
    local float UnitCost;
    local int AmmoToBuy;
    local int AmmoMissing;
    local int AffordableAmmo;
	local KFWeapon SecondaryWeapon;
	local Ammunition SecondaryAmmo;
	local class<KFWeaponPickup> SecondaryPickupClass;
	local class<BallisticPickup> SecondaryBallisticPickup;
	local int RequestedAmmo;
	local int AmmoPrice;

    // Find the player's existing ballistic hand grenade.
    if (AClass == class'FragAmmo' || Class<BallisticHandGrenadeAmmo>(AClass) != None)
    {
        for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
        {
            Grenade = BallisticHandGrenade(Inv);

            if (Grenade != None && Grenade.GetGrenadeAmmo() != None)
				break;

            Grenade = None;
        }

        if (Grenade != None)
        {
            if (!CanBuyNow())
            {
                SetTraderUpdate();
                return false;
            }

            GrenadeAmmo = Grenade.GetGrenadeAmmo();
            GrenadePickupClass = Class<KFWeaponPickup>(Grenade.PickupClass);
            KFPRI = KFPlayerReplicationInfo(PlayerReplicationInfo);

            if (GrenadePickupClass == None || KFPRI == None)
            {
                SetTraderUpdate();
                return false;
            }

            // Grenade and Utility capacity is always 5.
			GrenadeAmmo.MaxAmmo = 5;

            AmmoMissing = GrenadeAmmo.MaxAmmo - GrenadeAmmo.AmmoAmount;

            if (AmmoMissing <= 0)
            {
                SetTraderUpdate();
                return false;
            }

            // The shared grenade pickup defines the price per grenade.
            UnitCost = GrenadePickupClass.default.AmmoCost;

            if (KFPRI.ClientVeteranSkill != None)
                UnitCost *= KFPRI.ClientVeteranSkill.static.GetAmmoCostScaling(KFPRI, GrenadePickupClass);

            UnitCost = Max(1.0, float(int(UnitCost)));

            // A single purchase buys one grenade; a refill buys all missing grenades.
            if (bOnlyClip)
                AmmoToBuy = Min(BallisticHandGrenadeAmmo(GrenadeAmmo).AmmoPickupAmount, AmmoMissing);
            else
                AmmoToBuy = AmmoMissing;

            if (PlayerReplicationInfo.Score < UnitCost)
            {
                SetTraderUpdate();
                return false;
            }

            // Allow a partial refill when the player cannot afford the full amount.
            AffordableAmmo = int(PlayerReplicationInfo.Score / UnitCost);
            AmmoToBuy = Min(AmmoToBuy, AffordableAmmo);

            if (AmmoToBuy <= 0)
            {
                SetTraderUpdate();
                return false;
            }

			PlayerReplicationInfo.Score -= float(AmmoToBuy) * UnitCost;

			GrenadeAmmo.AddAmmo(AmmoToBuy);

            SetTraderUpdate();

            return true;
        }
    }

	//=========================================================================
    // BALLISTIC WEAPON SECONDARY AMMUNITION
    //=========================================================================

    SecondaryWeapon = None;
    SecondaryAmmo = None;

    // Find the weapon and its secondary ammunition instance.
    for (Inv = Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (Inv.Class == AClass)
            SecondaryAmmo = Ammunition(Inv);

        if (SecondaryWeapon == None && KFWeapon(Inv) != None
            && KFWeapon(Inv).bHasSecondaryAmmo
            && KFWeapon(Inv).FireModeClass[1] != None
            && KFWeapon(Inv).FireModeClass[1].default.AmmoClass == AClass)
        {
            SecondaryWeapon = KFWeapon(Inv);
        }
    }

    if (SecondaryWeapon != None)
    {
        if (!CanBuyNow())
        {
            SetTraderUpdate();
            return false;
        }

        SecondaryPickupClass = Class<KFWeaponPickup>(SecondaryWeapon.PickupClass);
        SecondaryBallisticPickup = Class<BallisticPickup>(SecondaryPickupClass);
        KFPRI = KFPlayerReplicationInfo(PlayerReplicationInfo);

        if (SecondaryAmmo == None || SecondaryPickupClass == None)
        {
            SetTraderUpdate();
            return false;
        }

        // Apply the player's ammunition capacity bonus.
        SecondaryAmmo.MaxAmmo = SecondaryAmmo.default.MaxAmmo;

        if (KFPRI != None && KFPRI.ClientVeteranSkill != None)
        {
            SecondaryAmmo.MaxAmmo = int(
                float(SecondaryAmmo.MaxAmmo)
                * KFPRI.ClientVeteranSkill.static.AddExtraAmmoFor(KFPRI, AClass)
            );
        }

        AmmoMissing = SecondaryAmmo.MaxAmmo - SecondaryAmmo.AmmoAmount;

        if (AmmoMissing <= 0)
        {
            SetTraderUpdate();
            return false;
        }

        // SecondaryAmmoCost overrides the weapon's normal AmmoCost.
        UnitCost = SecondaryPickupClass.default.AmmoCost;

        if (SecondaryBallisticPickup != None
            && SecondaryBallisticPickup.default.SecondaryAmmoCost > 0)
        {
            UnitCost = SecondaryBallisticPickup.default.SecondaryAmmoCost;
        }

        if (KFPRI != None && KFPRI.ClientVeteranSkill != None)
        {
            UnitCost *= KFPRI.ClientVeteranSkill.static.GetAmmoCostScaling(
                KFPRI,
                SecondaryPickupClass
            );
        }

        // Mag buys one secondary round; Fill buys all remaining rounds.
        if (bOnlyClip)
        {
            if (KFPRI != None && KFPRI.ClientVeteranSkill != None)
            {
                AmmoToBuy = int(
                    KFPRI.ClientVeteranSkill.static.GetMagCapacityMod(
                        KFPRI,
                        SecondaryWeapon
                    )
                );
            }
            else
                AmmoToBuy = 1;
        }
        else
            AmmoToBuy = AmmoMissing;

        AmmoToBuy = Min(AmmoToBuy, AmmoMissing);
        RequestedAmmo = AmmoToBuy;

        if (AmmoToBuy <= 0)
        {
            SetTraderUpdate();
            return false;
        }

        // Calculate the purchase price.
        // Match KF1's integer price calculation.
        AffordableAmmo = AmmoToBuy;
        AmmoPrice = int(float(AffordableAmmo) * UnitCost);

        // Allow partial purchases when the player cannot afford everything.
        while (AffordableAmmo > 0 && PlayerReplicationInfo.Score < AmmoPrice)
        {
            AffordableAmmo--;
            AmmoPrice = int(float(AffordableAmmo) * UnitCost);
        }

        AmmoToBuy = AffordableAmmo;

        if (AmmoToBuy <= 0)
        {
            SetTraderUpdate();
            return false;
        }

        // Pay and replenish the existing ammunition instance.
        PlayerReplicationInfo.Score -= AmmoPrice;
        SecondaryAmmo.AddAmmo(AmmoToBuy);

        SetTraderUpdate();

        return true;
    }

    // Preserve the normal KF1 purchase path for every other ammunition type.
    return Super.ServerBuyAmmo(AClass, bOnlyClip);
}


//=============================================================================
// DARK STAR MOVEMENT BONUS
//=============================================================================

simulated function SetDarkStarMovementBonus(bool bEnable)
{
    local KFWeapon KFWeap;
    local KFPlayerReplicationInfo KFPRI;

    KFWeap = KFWeapon(Weapon);

    if (KFWeap == None ||
        Weapon_RSDarkStar_Main(Weapon) == None)
        return;

    // Enable or disable the standard KF1 melee movement bonus.
    KFWeap.bSpeedMeUp = bEnable;

    // Start with the normal KF1 melee bonus.
    BaseMeleeIncrease = default.BaseMeleeIncrease;

    KFPRI = KFPlayerReplicationInfo(PlayerReplicationInfo);

    if (KFPRI != None && KFPRI.ClientVeteranSkill != None)
    {
        BaseMeleeIncrease +=
            KFPRI.ClientVeteranSkill.Static.GetMeleeMovementSpeedModifier(KFPRI);
    }

    if (bEnable)
    {
        // Additional 0.1 offsets the Dark Star's weight penalty,
        // bringing its movement bonus to 20% of base GroundSpeed.
        BaseMeleeIncrease += 0.1;

        InventorySpeedModifier =
            (default.GroundSpeed * BaseMeleeIncrease)
            - (KFWeap.Weight * 2);
    }
    else
    {
        // Return to normal movement speed.
        InventorySpeedModifier = 0;
    }
}


defaultproperties
{
    RequiredEquipment(3)="BW_WD000_KF.Tool_ICIS25_Main"
	DefaultGrenadeClass=class'BW_WD000_KF.Utility_NRP57Grenade_Main'
}