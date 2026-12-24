class Weapon_MarlinDualRifle_Main extends BallisticWeapon;

var() name ShovelReloadLoopLeftAnimation;
var() name ShovelReloadLoopRightAnimation;
var() name HiddenBones[2];

var name MarlinReloadLoopLeftAnimation;
var name MarlinReloadLoopRightAnimation;
var bool bMarlinReloadLoopCached;
var int MarlinReloadStartAmmo;

simulated function BringUp(optional Weapon PrevWeapon)
{
    local int i;

    UpdateClipAnimations();

    Super.BringUp(PrevWeapon);

    UpdateClipAnimations();

    if (Instigator != None && Instigator.IsLocallyControlled())
    {
        for (i = 0; i < ArrayCount(HiddenBones); i++)
        {
            if (HiddenBones[i] != '')
                SetBoneScale(i, 0.0, HiddenBones[i]);
        }
    }
}

simulated function bool WasLastDualFireLeft()
{
    local BallisticInstantFire BIF;

    BIF = BallisticInstantFire(FireMode[0]);

    if (BIF != None)
        return BIF.bLastDualFireLeft;

    return false;
}

function Weapon_MarlinRifle_Main ConvertToSingle()
{
    local Weapon_MarlinRifle_Main SingleWeapon;

    if (Instigator == None)
        return None;

    SingleWeapon = Spawn(Class'BW_WD002_KF.Weapon_MarlinRifle_Main');

    if (SingleWeapon == None)
        return None;

    SingleWeapon.GiveTo(Instigator);

    SingleWeapon.Ammo[0].AmmoAmount = AmmoAmount(0) / 2;
    SingleWeapon.MagAmmoRemaining = MagAmmoRemaining / 2;

    return SingleWeapon;
}

function DropFrom(vector StartLocation)
{
    local int m;
    local Pickup Pickup;
    local Weapon_MarlinRifle_Main SingleWeapon;
    local int AmmoThrown, OtherAmmo, OtherMagAmmo;

    if (!bCanThrow)
        return;

    AmmoThrown = AmmoAmount(0);
    ClientWeaponThrown();

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (FireMode[m].bIsFiring)
            StopFire(m);
    }

    if (Instigator != None)
        DetachFromPawn(Instigator);

    if (Instigator != None && Instigator.Health > 0)
    {
        OtherAmmo = AmmoThrown / 2;
        AmmoThrown -= OtherAmmo;

        OtherMagAmmo = MagAmmoRemaining / 2;
        MagAmmoRemaining = Max(MagAmmoRemaining - OtherMagAmmo, 0);

        SingleWeapon = Spawn(Class'BW_WD002_KF.Weapon_MarlinRifle_Main');

        if (SingleWeapon != None)
        {
            SingleWeapon.GiveTo(Instigator);

            SingleWeapon.Ammo[0].AmmoAmount = OtherAmmo;
            SingleWeapon.MagAmmoRemaining = OtherMagAmmo;
        }
    }

    Pickup = Spawn(Class'BW_WD002_KF.Weapon_MarlinRifle_Pickup',,, StartLocation);

    if (Pickup != None)
	{
		Pickup.InitDroppedPickupFor(self);

		Pickup.Velocity = Velocity;
		WeaponPickup(Pickup).AmmoAmount[0] = AmmoThrown;

		if (KFWeaponPickup(Pickup) != None)
			KFWeaponPickup(Pickup).MagAmmoRemaining = MagAmmoRemaining;

		if (Instigator != None && Instigator.Health > 0)
			WeaponPickup(Pickup).bThrown = true;
	}

    Destroyed();
    Destroy();
}

function GiveTo(Pawn Other, optional Pickup Pickup)
{
    local Inventory I;
    local int OldAmmo;
    local bool bNoPickup;

    MagAmmoRemaining = 0;

    for (I = Other.Inventory; I != None; I = I.Inventory)
    {
        if (Weapon_MarlinRifle_Main(I) != None)
        {
            if (WeaponPickup(Pickup) != None)
            {
                WeaponPickup(Pickup).AmmoAmount[0] += Weapon(I).AmmoAmount(0);
            }
            else
            {
                OldAmmo = Weapon(I).AmmoAmount(0);
                bNoPickup = true;
            }

            MagAmmoRemaining = Weapon_MarlinRifle_Main(I).MagAmmoRemaining;

            I.Destroyed();
            I.Destroy();

            break;
        }
    }

    if (KFWeaponPickup(Pickup) != None && Pickup.bDropped)
        MagAmmoRemaining += KFWeaponPickup(Pickup).MagAmmoRemaining;
    else
        MagAmmoRemaining += Class'BW_WD002_KF.Weapon_MarlinRifle_Main'.Default.MagCapacity;

    UpdateMagCapacity(Other.PlayerReplicationInfo);

    MagAmmoRemaining = Clamp(MagAmmoRemaining, 0, MagCapacity);

    Super(Weapon).GiveTo(Other, Pickup);

    if (bNoPickup)
    {
        AddAmmo(OldAmmo, 0);
        Clamp(Ammo[0].AmmoAmount, 0, MaxAmmo(0));
    }
}

simulated function bool PutDown()
{
    UpdateClipAnimations();

    return Super.PutDown();
}

simulated function ZoomIn(bool bAnimateTransition)
{
    UpdateClipAnimations();

    Super.ZoomIn(bAnimateTransition);

    if (bAnimateTransition && SightIronsAnim != '')
        PlayAnim(SightIronsAnim, 1.0, 0.1);
}

simulated function ZoomOut(bool bAnimateTransition)
{
    UpdateClipAnimations();

    Super.ZoomOut(bAnimateTransition);

    if (bAnimateTransition && SightHipAnim != '')
        PlayAnim(SightHipAnim, 1.0, 0.1);
}

simulated function name GetShovelReloadLoopAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyLoop &&
        ShovelReloadEmptyLoopAnimation != '' &&
        HasAnim(ShovelReloadEmptyLoopAnimation))
        return ShovelReloadEmptyLoopAnimation;

    if (bShovelReload && bMarlinReloadLoopCached)
    {
        if (MagAmmoRemaining % 2 == 0)
        {
            if (MarlinReloadLoopLeftAnimation != '' && HasAnim(MarlinReloadLoopLeftAnimation))
                return MarlinReloadLoopLeftAnimation;
        }
        else
        {
            if (MarlinReloadLoopRightAnimation != '' && HasAnim(MarlinReloadLoopRightAnimation))
                return MarlinReloadLoopRightAnimation;
        }
    }

    return Super.GetShovelReloadLoopAnimation();
}

simulated function UpdateMagCapacity(PlayerReplicationInfo PRI)
{
    if (bShovelReload)
        return;

    Super.UpdateMagCapacity(PRI);
}

simulated function CacheMarlinReloadLoopAnimations()
{
    UpdateClipAnimations();

    MarlinReloadStartAmmo = MagAmmoRemaining;

    MarlinReloadLoopLeftAnimation = ShovelReloadLoopLeftAnimation;
    MarlinReloadLoopRightAnimation = ShovelReloadLoopRightAnimation;

    bMarlinReloadLoopCached = true;
}

simulated function name GetShovelReloadEndAnimation()
{
    // Started empty, finished with one round.
    if (bMarlinReloadLoopCached &&
        MarlinReloadStartAmmo == 0 &&
        MagAmmoRemaining == 1 &&
        HasAnim('ReloadEndRightOpenLeft'))
        return 'ReloadEndRightOpenLeft';

    return Super.GetShovelReloadEndAnimation();
}

function BeginBallisticShovelReload()
{
    CacheMarlinReloadLoopAnimations();

    Super.BeginBallisticShovelReload();
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    if (!bMarlinReloadLoopCached)
        CacheMarlinReloadLoopAnimations();

    Super.ClientPlayShovelReloadAnimation(AnimName, bEmptyStart, NormalCapacity, ReloadMode);
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;
    local int ShovelReloadTargetCapacity;

    //=============================================================================
    // Shovel Reload
    //=============================================================================

    if (Channel == 0 && bShovelReload)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        if (AnimName == GetShovelReloadStartAnimation())
        {
            PlayShovelReloadLoopAnimation();
            return;
        }

        if (AnimName == MarlinReloadLoopLeftAnimation ||
			AnimName == MarlinReloadLoopRightAnimation)
        {
            ShovelReloadTargetCapacity = MagCapacity;

            if (ShovelReloadMode == 0 && bShovelReloadEmptyStart)
                ShovelReloadTargetCapacity = ShovelReloadNormalCapacity;

            if (bShovelReloadEndRequested ||
                (ShovelReloadMode == 0 && MagAmmoRemaining >= ShovelReloadTargetCapacity))
            {
                bShovelReloadEndRequested = false;
                bShovelReloadLooping = false;
                PlayShovelReloadEndAnimation();
            }
            else
                PlayShovelReloadLoopAnimation();

            return;
        }

        if (AnimName == GetShovelReloadEndAnimation())
        {
            bShovelReload = false;
			bMarlinReloadLoopCached = false;
			MarlinReloadLoopLeftAnimation = '';
			MarlinReloadLoopRightAnimation = '';
            bShovelReloadLooping = false;
            bShovelReloadCancelRequested = false;
            bShovelReloadEndRequested = false;
            bIsReloading = false;
            bBallisticReload = false;
            bBallisticReloadClipIn = false;
            bReloadResumePending = false;

            UpdateMagCapacity(Instigator.PlayerReplicationInfo);

            PlayIdle();
            return;
        }
    }

	if (Channel == 0)
		UpdateClipAnimations();

    Super.AnimEnd(Channel);

	//=============================================================================
	// DUAL FIRE IDLE UPDATE
	//=============================================================================

	if (Channel == DualFireLeftChannel || Channel == DualFireRightChannel)
	{
		if (!bDualFireLeftPlaying &&
			!bDualFireRightPlaying &&
			!bIsReloading &&
			!bBallisticReload &&
			!bBallisticReloadClipIn)
		{
			PlayIdle();
		}

		return;
	}
}

simulated function PlayDualFireAnimation(bool bLeft)
{
    local BallisticInstantFire BIF;
    local int AmmoBeforeShot;

    BIF = BallisticInstantFire(FireMode[0]);

    if (BIF != None)
    {
        AmmoBeforeShot = MagAmmoRemaining;

        if (Role == ROLE_Authority)
            AmmoBeforeShot += BIF.AmmoPerFire;

        UpdateClipFireAnimations(AmmoBeforeShot);

        bLeft = (AmmoBeforeShot % 2) != 0;

        // Keep the muzzle flash and animation on the same gun.
        BIF.bLastDualFireLeft = bLeft;
    }

    Super.PlayDualFireAnimation(bLeft);
}

simulated function UpdateClipAnimations()
{
    UpdateClipFireAnimations(MagAmmoRemaining);
	
	if (MagAmmoRemaining <= 0)
    {
        IdleAnim = 'IdleOpen';
        IdleAimAnim = 'SightIdleOpen';

        MeleeFireAnim = 'MeleeFireOpen';
        MeleePrepAnim = 'MeleePrepOpen';

        SelectAnim = 'PulloutOpen';
        PutDownAnim = 'PutawayOpen';

        SightIronsAnim = 'SightIronsOpen';
        SightHipAnim = 'SightHipOpen';

        ShovelReloadStartAnimation = 'ReloadStartOpen';
        ShovelReloadLoopLeftAnimation = 'ReloadLoopLeftOpen';
        ShovelReloadLoopRightAnimation = 'ReloadLoopRightOpen';
        ShovelReloadEndAnimation = 'ReloadEndOpen';
    }
    else if (MagAmmoRemaining == 1)
    {
        IdleAnim = 'IdleOpenRight';
        IdleAimAnim = 'SightIdleOpenRight';

        MeleeFireAnim = 'MeleeFireOpenRight';
        MeleePrepAnim = 'MeleePrepOpenRight';

        SelectAnim = 'PulloutOpenRight';
        PutDownAnim = 'PutawayOpenRight';

        SightIronsAnim = 'SightIronsOpenRight';
        SightHipAnim = 'SightHipOpenRight';

        ShovelReloadStartAnimation = 'ReloadStartOpenRight';
        ShovelReloadLoopLeftAnimation = 'ReloadLoopLeftOpenRight';
        ShovelReloadLoopRightAnimation = 'ReloadLoopRightOpenRight';
        ShovelReloadEndAnimation = 'ReloadEndOpenRight';
    }
    else
    {
        IdleAnim = default.IdleAnim;
        IdleAimAnim = default.IdleAimAnim;

        if (MeleeFireMode != None)
		{
			MeleeFireAnim = MeleeFireMode.default.MeleeFireAnim;
			MeleePrepAnim = MeleeFireMode.default.MeleePrepAnim;
		}

        SelectAnim = default.SelectAnim;
        PutDownAnim = default.PutDownAnim;

        SightIronsAnim = default.SightIronsAnim;
        SightHipAnim = default.SightHipAnim;

        ShovelReloadStartAnimation = default.ShovelReloadStartAnimation;
        ShovelReloadLoopLeftAnimation = default.ShovelReloadLoopLeftAnimation;
        ShovelReloadLoopRightAnimation = default.ShovelReloadLoopRightAnimation;
        ShovelReloadEndAnimation = default.ShovelReloadEndAnimation;
    }
}

simulated function PlayIdle()
{
    UpdateClipAnimations();
    Super.PlayIdle();
}

simulated function UpdateClipFireAnimations(int ClipAmmo)
{
    if (ClipAmmo == 1)
    {
        FireAnimLeft = 'FireLeftOpen';
        SightFireAnimLeft = 'SightFireOpenLeft';

        FireAnimRight = default.FireAnimRight;
        SightFireAnimRight = default.SightFireAnimRight;
    }
    else if (ClipAmmo == 2)
    {
        FireAnimLeft = default.FireAnimLeft;
        SightFireAnimLeft = default.SightFireAnimLeft;

        FireAnimRight = 'FireRightOpen';
        SightFireAnimRight = 'SightFireOpenRight';
    }
    else
    {
        FireAnimLeft = default.FireAnimLeft;
        SightFireAnimLeft = default.SightFireAnimLeft;

        FireAnimRight = default.FireAnimRight;
        SightFireAnimRight = default.SightFireAnimRight;
    }
}

simulated event OnZoomInFinished()
{
    local name AnimName;
    local float Frame;
    local float Rate;

    UpdateClipAnimations();

    GetAnimParams(0, AnimName, Frame, Rate);

    if (AnimName == SightIronsAnim)
    {
        PlayIdle();
        return;
    }

    Super.OnZoomInFinished();
}

simulated event OnZoomOutFinished()
{
    local name AnimName;
    local float Frame;
    local float Rate;

    UpdateClipAnimations();

    //=============================================================================
    // DUAL WEAPON ADS RELOAD
    //=============================================================================

    if (bDualReloadAfterSightHip)
    {
        ReloadMeNow();
        bDualReloadAfterSightHip = false;
        return;
    }

    GetAnimParams(0, AnimName, Frame, Rate);

    if (AnimName == SightHipAnim)
    {
        PlayIdle();
        return;
    }

    Super.OnZoomOutFinished();
}

simulated function Notify_EjectBrassLeft()
{
    local BallisticInstantFire BIF;
    local bool bPreviousSide;

    BIF = BallisticInstantFire(FireMode[0]);

    if (BIF == None)
        return;

    bPreviousSide = BIF.bLastDualFireLeft;
    BIF.bLastDualFireLeft = true;
    BIF.EjectBrass();
    BIF.bLastDualFireLeft = bPreviousSide;
}

simulated function Notify_EjectBrassRight()
{
    local BallisticInstantFire BIF;
    local bool bPreviousSide;

    BIF = BallisticInstantFire(FireMode[0]);

    if (BIF == None)
        return;

    bPreviousSide = BIF.bLastDualFireLeft;
    BIF.bLastDualFireLeft = false;
    BIF.EjectBrass();
    BIF.bLastDualFireLeft = bPreviousSide;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_MarlinDualRifle_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_Attachment'

	SelectSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Cock')
    ClipInSound=(Sound=SoundGroup'BWKF_WD002_Marlin_SN.Marlin.Mar-Shell')
	
	WeaponReloadAnim=Reload_Winchester
    ItemName="Dual Redwood 6000 'Deermaster'"
	Description="Redwood Firearms are well known for their high quality hunting and sport rifles and ammuntion. One of their most successful rifles, the '6000 Deermaster', is widely recognised as an excellent hunting weapon. It has only ever been used by civilians for hunting and sporting competitions. Although not used by miltary forces, for it's inconvenient operational design, it is still a powerful weapon, using specified .341 cal ammunition. The heavy wooden stock is useful as a blunt instrument should the user require it in a desperate situation."
	
    MagCapacity=16

    Mesh=Mesh'BWKF_WD002_Marlin_A.MarlinDual_FP_Mesh'
	DrawScale=2.000000

	WeaponModes(0)=(ModeName="Lever Action",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=12
    InventoryGroup=3
    GroupOffset=7
    Weight=12.000000
    bModeZeroCanDryFire=True
    SellValue=600
	bPlusOne=True
	bShowAmmoAsRounds=True
	bDualWeapon=True
	
	bShovelLoadPrimary=True
	bShovelLoadEmptyStart=True
	bShovelLoadEmptyLoop=True
	bShovelLoadEmptyEnd=True
	ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopLeftAnimation=ReloadLoopLeft
	ShovelReloadLoopRightAnimation=ReloadLoopRight
    ShovelReloadEndAnimation=ReloadEnd
	ShovelReloadEmptyStartAnimation=ReloadStartOpen
	ShovelReloadEmptyEndAnimation=ReloadEndOpen

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True
	WeaponInertiaADSScale=0.005

	HudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinDual_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinDual_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinDual'

	ZoomInRotation=(Pitch=0,Yaw=0,Roll=0)
    PlayerViewOffset=(X=25.000000,Y=-0.500000,Z=-7.000000)
	SightOffset=(X=10.000000,Z=-3.000000)
    SightFXClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_SightLEDS'
    SightFXBone="tip"
	LeftSightFXClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_SightLEDS'
	LeftSightFXBone="tip-2"
	
	HiddenBones(0)=Gauss
	HiddenBones(1)=Gauss-2
}