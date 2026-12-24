class Weapon_MarlinRifle_Main extends BallisticWeapon;

var name SelectedEmptyReloadEndAnimation;

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (MagAmmoRemaining <= 0)
        SelectAnim = 'PulloutEmpty';
    else
        SelectAnim = default.SelectAnim;

    Super.BringUp(PrevWeapon);

    if (Instigator != None && Instigator.IsLocallyControlled())
        SetBoneScale(0, 0.0, 'Gauss');
}

function bool HandlePickupQuery(Pickup Item)
{
    if (Item.InventoryType == Class)
    {
        if (KFPlayerController(Instigator.Controller) != None)
        {
            KFPlayerController(Instigator.Controller).PendingAmmo = WeaponPickup(Item).AmmoAmount[0];
        }

        return false;
    }

    return Super.HandlePickupQuery(Item);
}

simulated function bool PutDown()
{
    if (MagAmmoRemaining <= 0)
        PutDownAnim = 'PutawayEmpty';
    else
        PutDownAnim = default.PutDownAnim;

    return Super.PutDown();
}

simulated function PlayIdle()
{
    // Preserve normal melee preparation.
    if (MeleeState == MS_Pending)
    {
        Super.PlayIdle();
        return;
    }

    if (MagAmmoRemaining <= 0)
    {
        if (bAimingRifle)
        {
            if (HasAnim('SightIdleEmpty'))
            {
                PlayAnim('SightIdleEmpty', 1.0);
                FreezeAnimAt(0.0);
            }
            else
                Super.PlayIdle();
        }
        else if (HasAnim('IdleEmpty'))
			LoopAnim('IdleEmpty', 1.0);
        else
            Super.PlayIdle();
    }
    else
        Super.PlayIdle();
}

function BeginBallisticShovelReload()
{
    SelectedEmptyReloadEndAnimation = '';
    Super.BeginBallisticShovelReload();
}

simulated function name GetShovelReloadEndAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyEnd)
    {
        if (SelectedEmptyReloadEndAnimation == '')
        {
            if (FRand() < 0.8)
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmptyNormal';
            else
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmpty';
        }

        if (HasAnim(SelectedEmptyReloadEndAnimation))
            return SelectedEmptyReloadEndAnimation;
    }

    return Super.GetShovelReloadEndAnimation();
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    if (AnimName == 'ReloadEndEmptyNormal' || AnimName == 'ReloadEndEmpty')
        SelectedEmptyReloadEndAnimation = AnimName;

    Super.ClientPlayShovelReloadAnimation(AnimName, bEmptyStart, NormalCapacity, ReloadMode);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_MarlinRifle_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_MarlinRifle_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_MarlinRifle_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_MarlinRifle_Attachment'

	SelectSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Cock')
    ClipInSound=(Sound=SoundGroup'BWKF_WD002_Marlin_SN.Marlin.Mar-Shell')
	
	WeaponReloadAnim=Reload_Winchester
    ItemName="Redwood 6000 'Deermaster'"
	Description="Redwood Firearms are well known for their high quality hunting and sport rifles and ammuntion. One of their most successful rifles, the '6000 Deermaster', is widely recognised as an excellent hunting weapon. It has only ever been used by civilians for hunting and sporting competitions. Although not used by miltary forces, for it's inconvenient operational design, it is still a powerful weapon, using specified .341 cal ammunition. The heavy wooden stock is useful as a blunt instrument should the user require it in a desperate situation."
	
    MagCapacity=8

    Mesh=Mesh'BWKF_WD002_Marlin_A.Marlin_FP_Mesh'
	DrawScale=2.000000

	WeaponModes(0)=(ModeName="Lever Action",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=6
    InventoryGroup=3
    GroupOffset=6
    Weight=6.000000
    bModeZeroCanDryFire=True
    SellValue=300
	bPlusOne=True
	bShowAmmoAsRounds=True
	
	bShovelLoadPrimary=True
	bShovelLoadEmptyStart=True
	bShovelLoadEmptyLoop=True
	bShovelLoadEmptyEnd=True
	ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadEnd
	ShovelReloadEmptyStartAnimation=ReloadStartEmpty
	ShovelReloadEmptyLoopAnimation=ReloadLoopEmpty
	ShovelReloadEmptyEndAnimation=ReloadEndEmptyNormal

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True
	WeaponInertiaADSScale=0.005

	HudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_Marlin_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_Marlin_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_Marlin'

    PlayerViewOffset=(X=7.000000,Y=7.000000,Z=-7.000000)
    SightFXClass=Class'BW_WD002_KF.Weapon_MarlinRifle_SightLEDS'
    SightFXBone="tip"
}