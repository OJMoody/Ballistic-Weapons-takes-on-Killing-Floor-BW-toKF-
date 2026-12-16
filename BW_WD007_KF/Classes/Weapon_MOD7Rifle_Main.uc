class Weapon_MOD7Rifle_Main extends BallisticWeapon;

var name SelectedEmptyReloadEndAnimation;

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (MagAmmoRemaining <= 0)
        SelectAnim = 'PulloutEmpty';
    else
        SelectAnim = default.SelectAnim;

    Super.BringUp(PrevWeapon);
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
            if (FRand() < 0.99)
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmpty';
            else
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmptySpecial';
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
	FireModeClass(0)=Class'BW_WD007_KF.Weapon_MOD7Rifle_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_MeleeFire'
    PickupClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Pickup'
    AttachmentClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Attachment'

	SelectSoundRef="BWKF_Marlin_SN.Marlin.Mar-Pullout"
    PulloutSound=(Sound=Sound'BWKF_Marlin_SN.Marlin.Mar-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_Marlin_SN.Marlin.Mar-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_Marlin_SN.Marlin.Mar-Cock')
    ClipInSound=(Sound=SoundGroup'BWKF_Marlin_SN.Marlin.Mar-Shell')
	
	WeaponReloadAnim=Reload_Winchester
    ItemName="Redwood Mod-7X Evolution"
	Description=""
	
    MagCapacity=8

    Mesh=Mesh'BWKF_MOD7_A.MOD7X_FP_Mesh'
	DrawScale=2.000000

	WeaponModes(0)=(ModeName="Lever Action",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=5
    InventoryGroup=3
    GroupOffset=1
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
    ZoomTime=0.4
    FastZoomOutTime=0.2
    bHasAimingMode=True

	HudImage=Texture'BWKF_MOD7_T.Icons.MedIcon_MOD7_Unselected'
    SelectedHudImage=Texture'BWKF_MOD7_T.Icons.MedIcon_MOD7_Selected'
	TraderInfoTexture=Texture'BWKF_MOD7_T.Icons.MedIcon_MOD7'

    PlayerViewOffset=(X=20.000000,Y=10.000000,Z=-7.000000)
    SightFXClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_SightLEDS'
    SightFXBone="tip"
	
	bScoped=True
	ScopeTextureOverlay=Texture'BWKF_MOD7_T.Scope.MOD7ScopeView'
	ScopeMaskMaterial=Texture'BWKF_MOD7_T.Scope.MOD7ScopeViewRender'
	ScopeFallbackMaterial=Combiner'BWKF_MOD7_T.Scope.MOD7Lens_cmb'
	ScopeLensMaterialID=2
	ScopePortalFOV=8.0
	ScopePortalFOVHigh=8.0
}