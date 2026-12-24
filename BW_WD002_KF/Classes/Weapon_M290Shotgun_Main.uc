class Weapon_M290Shotgun_Main extends BallisticWeapon;

var bool bOneBarrelFired;
var bool bReloadEmptyPlaying;
var bool bReloadEmptyFinishPending;

var byte ThirdPersonFireBarrel;

var bool bM290FireRight;
var bool bM290PredictedFireRight;
var byte bM290PredictedBarrel;

replication
{
    reliable if (Role == ROLE_Authority)
        ThirdPersonFireBarrel, bM290FireRight, bOneBarrelFired, ClientPlayM290FireEffects;
}

simulated function Weapon_M290Shotgun_SecondaryFire GetSecondaryFireMode()
{
    return Weapon_M290Shotgun_SecondaryFire(FireMode[1]);
}

simulated function ClientPlayM290FireEffects(byte Barrel)
{
    if (Role == ROLE_Authority)
        return;

    if (FireMode[1] != None)
        Weapon_M290Shotgun_SecondaryFire(FireMode[1]).ClientPlayConfirmedFire(Barrel);
}

simulated function bool ConsumeAmmo(int Mode, float Load, optional bool bAmountNeededIsMax)
{
    local bool bResult;
    local int FollowupAmmo;

    if (Mode == 0 && (bOneBarrelFired || MagAmmoRemaining == 1))
    {
        FollowupAmmo = Weapon_M290Shotgun_SecondaryFire(FireMode[1]).AmmoPerFire;
        return Super.ConsumeAmmo(Mode, FollowupAmmo, bAmountNeededIsMax);
    }

    bResult = Super.ConsumeAmmo(Mode, Load, bAmountNeededIsMax);

    if (bResult && Mode == 0 && Load > 1)
        MagAmmoRemaining -= int(Load) - 1;

    return bResult;
}

simulated function int GetSecondaryAmmoPerFire()
{
    return Weapon_M290Shotgun_SecondaryFire(FireMode[1]).AmmoPerFire;
}

simulated function int GetSecondaryProjPerFire()
{
    return Weapon_M290Shotgun_SecondaryFire(FireMode[1]).ProjPerFire;
}

simulated function name GetSecondaryFireAnim()
{
    if (bM290FireRight)
        return 'FireRight';

    return 'FireLeft';
}

simulated function ResetSecondaryFireAnim()
{
    bM290FireRight = false;
    bM290PredictedFireRight = false;
    bM290PredictedBarrel = 1;
}

simulated function ActuallyFinishReloading()
{
    if (Role < ROLE_Authority && bReloadEmptyPlaying)
    {
        bReloadEmptyFinishPending = true;
        return;
    }

    Super.ActuallyFinishReloading();

    if (MagAmmoRemaining == 0)
    {
        bOneBarrelFired = false;
        ResetSecondaryFireAnim();
    }
}

simulated function bool StartFire(int Mode)
{
    if ((bIsReloading || bBallisticReload || bReloadResumePlaying) && !bShovelReload)
        return false;

    return Super.StartFire(Mode);
}

function PlayFireAnimation(name AnimName, float AnimRate, float TweenTime, int Channel)
{
    if (bAimingRifle)
    {
        switch (AnimName)
        {
            case 'Fire':
                AnimName = 'SightFire';
                break;

            case 'FireLeft':
                AnimName = 'SightFireLeft';
                break;

            case 'FireRight':
                AnimName = 'SightFireRight';
                break;

            case 'FireNoCock':
                AnimName = 'SightFireNoCock';
                break;

            case 'FireRightNoCock':
                AnimName = 'SightFireRightNoCock';
                break;
        }
    }

    Super.PlayFireAnimation(AnimName, AnimRate, TweenTime, Channel);
}

exec function ReloadMeNow()
{
    local name SavedReloadAnim;

    if (bIsReloading || bBallisticReload || bBallisticAltReload ||
        bBallisticReloadClipIn || bReloadPending)
        return;

    SavedReloadAnim = ReloadAnim;

    if (MagAmmoRemaining <= 0)
        ReloadAnim = 'ReloadEmpty';
    else
        ReloadAnim = 'Reload';

    bReloadEmptyFinishPending = false;

    Super.ReloadMeNow();

    ReloadAnim = SavedReloadAnim;

    // Only lock the weapon if the reload actually started.
    if (Role < ROLE_Authority && MagAmmoRemaining <= 0 && (bIsReloading || bBallisticReload))
		bReloadEmptyPlaying = true;
	else
		bReloadEmptyPlaying = false;
}

simulated function ClientReload()
{
    local name SavedReloadAnim;

    SavedReloadAnim = ReloadAnim;

    if (MagAmmoRemaining <= 0)
    {
        ReloadAnim = 'ReloadEmpty';
        bReloadEmptyPlaying = true;
        bReloadEmptyFinishPending = false;
    }

    Super.ClientReload();

    ReloadAnim = SavedReloadAnim;
}

simulated function bool IsActionLocked()
{
    local name AnimName;
    local float AnimFrame;
    local float AnimRate;

    if (Role < ROLE_Authority && bReloadEmptyPlaying)
        return true;

    GetAnimParams(0, AnimName, AnimFrame, AnimRate);

    if (AnimName == 'Fire' || AnimName == 'FireLeft' || AnimName == 'FireRight' ||
		AnimName == 'FireNoCock' || AnimName == 'FireRightNoCock' ||
		AnimName == 'SightFire' || AnimName == 'SightFireLeft' ||
		AnimName == 'SightFireRight' || AnimName == 'SightFireNoCock' ||
		AnimName == 'SightFireRightNoCock')
		return true;
	
    return Super.IsActionLocked();
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local name SavedReloadAnim;
    local name SavedResumeAnim;
    local float AnimFrame;
    local float AnimRate;

    if (Channel == 0)
	{
		GetAnimParams(0, AnimName, AnimFrame, AnimRate);

        if (bReloadEmptyPlaying && (AnimName == 'ReloadEmpty' || AnimName == 'Reload'))
        {
            bReloadEmptyPlaying = false;

            if (bReloadEmptyFinishPending)
            {
                bReloadEmptyFinishPending = false;
                Super.ActuallyFinishReloading();

                if (MagAmmoRemaining == 0)
                {
                    bOneBarrelFired = false;
                    ResetSecondaryFireAnim();
                }

                return;
            }
        }

        if (bReloadResumePlaying && AnimName == 'ReloadResumeEmpty')
        {
            bReloadResumePlaying = false;
            WeaponReloadResumeAnimation = 'ReloadResumeEmpty';
        }

        if (AnimName == 'Fire' ||
            AnimName == 'FireLeft' ||
            AnimName == 'FireRight' ||
            AnimName == 'FireNoCock' ||
            AnimName == 'FireRightNoCock' ||
            AnimName == 'SightFire' ||
            AnimName == 'SightFireLeft' ||
            AnimName == 'SightFireRight' ||
            AnimName == 'SightFireNoCock' ||
            AnimName == 'SightFireRightNoCock')
        {
            if (Weapon_M290Shotgun_SecondaryFire(FireMode[1]) != None)
                Weapon_M290Shotgun_SecondaryFire(FireMode[1]).bM290PredictedFireLocked = false;

            PlayIdle();
            return;
        }

        SavedReloadAnim = ReloadAnim;
        SavedResumeAnim = WeaponReloadResumeAnimation;

        if (AnimName == 'ReloadEmpty')
            ReloadAnim = 'ReloadEmpty';

        if (AnimName == 'ReloadResumeEmpty')
            WeaponReloadResumeAnimation = 'ReloadResumeEmpty';

        Super.AnimEnd(Channel);

        ReloadAnim = SavedReloadAnim;
        WeaponReloadResumeAnimation = SavedResumeAnim;
        return;
    }

    Super.AnimEnd(Channel);
}

simulated function bool InterruptReload()
{
    if (MagAmmoRemaining == 0)
    {
        bReloadEmptyPlaying = false;
        bReloadEmptyFinishPending = false;
        WeaponReloadResumeAnimation = 'ReloadResumeEmpty';
    }
    else
        WeaponReloadResumeAnimation = 'ReloadResume';

    return Super.InterruptReload();
}

simulated function Sound GetSecondaryFireSound()
{
    return Weapon_M290Shotgun_SecondaryFire(FireMode[1]).FireSound;
}

simulated function Sound GetSecondaryStereoFireSound()
{
    return Weapon_M290Shotgun_SecondaryFire(FireMode[1]).StereoFireSound;
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    FireModeClass(0)=Class'BW_WD002_KF.Weapon_M290Shotgun_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_M290Shotgun_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_M290Shotgun_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_M290Shotgun_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_M290Shotgun_Attachment'
	
	WeaponReloadAnim=Reload_Shotgun
    ItemName="M290 Shotgun"
    Description="Another sturdy weapon by Black & Wood, the M290 has proven it's worth many times in combat situations, especially against alien forces, most notably the Krao. One of its greatest feats was during the second Human-Skrith war, when a wounded Captain in the UTC 27th Special Ops division single handedly defended an outpost from six advancing Krao companies, using the weapon�s wide spread to his advantage."
    
    MagCapacity=10

    Mesh=Mesh'BWKF_WD002_M290_A.M290_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_SemiAuto",Value=3.000000,bUnavailable=True)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=12
    InventoryGroup=4
    GroupOffset=3
    Weight=12.000000
    bModeZeroCanDryFire=True

    PlayerIronSightFOV=65
    ZoomTime=0.40
    FastZoomOutTime=0.2
    bHasAimingMode=True
	bShowAmmoAsRounds=True
	
	bShovelLoadPrimary=True
	ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadEnd
    ShovelReloadEmptyEndAnimation=ReloadEndEmpty
    bShovelLoadEmptyEnd=True
	
	HudImage=Texture'BWKF_WD002_M290_T.Icons.MedIcon_M290_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_M290_T.Icons.MedIcon_M290_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_M290_T.Icons.MedIcon_M290'

	DrawScale=0.300000
    PlayerViewOffset=(X=-35.00000,Y=10.000000,Z=-10.000000)
	SightOffset=(X=-10.000000)
    SelectSoundRef="BWKF_M806_SN.M806Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_M290_SN.M290.M290Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_M290_SN.M290.M290Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    SightFXClass=Class'BW_WD002_KF.Weapon_M290Shotgun_SightLEDs'
    SightFXBone="M290"
	
	WeaponInertiaADSScale=0.01
	
    ClipInSound=(Sound=Sound'BWKF_WD002_M290_SN.M290.M290LoadShell')
	CockSound=(Sound=Sound'BWKF_WD002_M290_SN.M290.M290Cock')
	
	bIsTier2Weapon=True
}