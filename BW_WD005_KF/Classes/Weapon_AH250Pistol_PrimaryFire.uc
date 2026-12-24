//=============================================================================
// AH250 Primary Fire
//=============================================================================
class Weapon_AH250Pistol_PrimaryFire extends BallisticInstantFire;


//=============================================================================
// AH250 ANIMATION STATE
//=============================================================================

var bool bAH250LastRound;


//=============================================================================
// FIRE
//=============================================================================

function PlayFiring()
{
    local name SavedFireAnim;
    local name SavedFireAimedAnim;
    local bool bActionLocked;
    local bool bLaserAnim;

    bActionLocked = BallisticWeapon(Weapon).IsActionLocked();
    bLaserAnim = Weapon_AH250Pistol_Main(Weapon).bLaserToggleInProgress;

    SavedFireAnim = FireAnim;
    SavedFireAimedAnim = FireAimedAnim;

    if (Weapon.Level.NetMode == NM_Client)
    {
        bSkipFireAnimation = true;
    }
    else
    {
        if (bAH250LastRound)
        {
            FireAnim = 'FireOpen';
            FireAimedAnim = 'SightFireOpen';
        }
        else
        {
            FireAnim = 'Fire';
            FireAimedAnim = 'SightFire';
        }
    }

    Super.PlayFiring();

    bSkipFireAnimation = false;

    FireAnim = SavedFireAnim;
    FireAimedAnim = SavedFireAimedAnim;
}

simulated function bool AllowFire()
{
    local Weapon_AH250Pistol_Main AH250;
    local bool bAllowed;
    local bool bTimerLocked;
    local float LockEnd;

    AH250 = Weapon_AH250Pistol_Main(Weapon);

    bAllowed = Super.AllowFire();

    if (AH250 != None)
    {
        LockEnd = AH250.LaserFireLockEndTime;
        bTimerLocked = AH250.IsActionLocked();
    }

    return bAllowed;
}

event ModeDoFire()
{
    local name AH250FireAnim;
    local bool bCanFire;
    local bool bActionLocked;

    bCanFire = AllowFire();
    bActionLocked = BallisticWeapon(Weapon).IsActionLocked();

    if (KFWeapon(Weapon) != None && bCanFire)
    {
        bAH250LastRound = KFWeapon(Weapon).MagAmmoRemaining == 1;

        if (BallisticWeapon(Weapon).Role == ROLE_Authority && Weapon.Level.NetMode != NM_Standalone)
        {
            if (KFWeap.bAimingRifle)
            {
                if (bAH250LastRound)
                    AH250FireAnim = 'SightFireOpen';
                else
                    AH250FireAnim = 'SightFire';
            }
            else
            {
                if (bAH250LastRound)
                    AH250FireAnim = 'FireOpen';
                else
                    AH250FireAnim = 'Fire';
            }

            BallisticWeapon(Weapon).ClientPlayFireAnimation(AH250FireAnim, FireAnimRate, TweenTime, 0);
        }
    }

    Super.ModeDoFire();
}

defaultproperties
{
    DamageType=Class'KFMod.DamTypeDualies'
    DamageMin=135
    DamageMax=150
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=SoundGroup'BWKF_WD005_AH250_SN.Eagle50-Fire'
    StereoFireSoundRef="BWKF_WD005_AH250_SN.Eagle50-Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.3
    RecoilRate=0.1
    maxVerticalRecoilAngle=2700
    maxHorizontalRecoilAngle=300
    TweenTime=0.025
    AmmoClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD005_KF.Weapon_AH250Pistol_FlashEmitter'
    aimerror=30.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=true
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    bRandomPitchFireSound=false
	
	BrassClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Brass'
}