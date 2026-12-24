class Weapon_A48EliteSkrithPistol_Main extends BallisticWeapon;

var float NextAmmoTickTime;

var float			HeatLevel;
var float 			HeatDeclineTime;

var bool bSightFXScaled;

simulated function float GetHUDCharge()
{
    return ChargeBar();
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (SightFX == None)
        bSightFXScaled = false;

    Super.BringUp(PrevWeapon);

    if (SightFX != None && !bSightFXScaled)
    {
        class'BallisticEmitter'.static.ScaleEmitter(Emitter(SightFX), 0.3);
        bSightFXScaled = true;
    }
}

exec function ReloadMeNow()
{
    // The A42 recharges its own cell. It has no reload action.
    bReloadPending = false;
}

simulated function DoAutoSwitch()
{
    // The A42 recharges its own cell, so never auto-switch.
}

simulated event Tick(float DT)
{
    Super.Tick(DT);

    if (!FireMode[1].IsFiring() && NextAmmoTickTime < Level.TimeSeconds)
    {
        if (Role == ROLE_Authority && MagAmmoRemaining < MagCapacity)
		{
			MagAmmoRemaining = Min(MagCapacity, MagAmmoRemaining + 1);

			if (Ammo[0] != None)
				Ammo[0].AmmoAmount = Min(Ammo[0].MaxAmmo, Ammo[0].AmmoAmount + 1);
		}

        NextAmmoTickTime = Level.TimeSeconds + 0.15;
    }

    if (HeatLevel > 0 && Level.TimeSeconds > HeatDeclineTime)
    {
        HeatLevel = FMax(HeatLevel - 10 * DT, 0);
    }
}

simulated function AddHeat(float Amount, float DeclineTime)
{
	if (bBerserk)
		Amount *= 0.75;
		
	HeatLevel += Amount;
	HeatDeclineTime = FMax(Level.TimeSeconds + DeclineTime, HeatDeclineTime);
	
	if (HeatLevel >= 9.75)
	{
		HeatLevel = 10;
		return;
	}
}

simulated function ClientSetHeat(float NewHeat)
{
	HeatLevel = NewHeat;
}

simulated function float ChargeBar()
{
    local Weapon_A48EliteSkrithPistol_SecondaryFire Secondary;

    if (FireMode[1].IsFiring())
    {
        Secondary = Weapon_A48EliteSkrithPistol_SecondaryFire(FireMode[1]);

        if (Secondary != None && Secondary.ChargeTime > 0)
            return FMin(
                Secondary.HoldTime / Secondary.ChargeTime,
                float(Secondary.MaxChargeSteps) / 5
            );
    }

    return HeatLevel / 10;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_Attachment'

	SelectSoundRef="BWKF_WD002_A42_SN.A42.A42-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_A42_SN.A42.A42-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_A42_SN.A42.A42-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	
    ItemName="A48 Elite Skrith Sidearm"
	Description="A48 Elite Skrith Sidearm||Manufacturer: Unknown Skrith Engineers|Primary: Tri Rapid-fire energy bolts|Secondary: Instant-hit beam||Believed to be the successor to the A42, the new A48 at first glance appears to be very similar to the infamous 'Whip', issued to all Skrith warriors.  Its similar appearance led to massive casualties before knowledge of its existence spread throughout the UTC Marine Corps. The new A48 boasts triple the firepower of its predecessor, reducing hapless marines to sizzling chunks within seconds. It also sports a new battery system that fully recharges the weapon much faster than before.  The A48 retains the beam mode from the older A42."
	
    MagCapacity=270

    Mesh=Mesh'BWKF_WD002_A42_A.A42E_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=2.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto")
	CurrentWeaponMode=2

    Priority=3
    InventoryGroup=2
    GroupOffset=8
    Weight=3.000000
    bModeZeroCanDryFire=False
    SellValue=150

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True

	HudImage=Texture'BWKF_WD002_A42_T.Icons.MedIcon_A42E_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_A42_T.Icons.MedIcon_A42E_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_A42_T.Icons.MedIcon_A42E'
	AmmoIcon=Texture'BWKF_WD002_A42_T.Icons.HUD_A42Ammo'
	HUDChargeIcon=Texture'BWKF_WD002_A42_T.Icons.HUD_Heat'

    PlayerViewOffset=(X=15.000000,Y=15.000000,Z=-8.000000)
    PlayerViewPivot=(Yaw=0)
	
	DrawScale=0.3
    SightFXClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_SightLEDS'
    SightFXBone="tip"
}