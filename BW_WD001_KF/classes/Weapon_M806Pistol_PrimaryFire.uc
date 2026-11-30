//=============================================================================
// M806A2 Primary Fire
//=============================================================================
class Weapon_M806Pistol_PrimaryFire extends BallisticInstantFire;


//=============================================================================
// M806 ANIMATION STATE
//=============================================================================

var bool bM806LastRound;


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
    bLaserAnim = Weapon_M806Pistol_Main(Weapon).bLaserToggleInProgress;

    Log("M806 PLAY FIRING: Role="$Weapon.Role$
        " NetMode="$Weapon.Level.NetMode$
        " Time="$Weapon.Level.TimeSeconds$
        " Mag="$KFWeapon(Weapon).MagAmmoRemaining$
        " ActionLocked="$bActionLocked$
        " LaserAnim="$bLaserAnim);

    SavedFireAnim = FireAnim;
    SavedFireAimedAnim = FireAimedAnim;

    if (Weapon.Level.NetMode == NM_Client)
    {
        bSkipFireAnimation = true;
    }
    else
    {
        if (bM806LastRound)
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
    local Weapon_M806Pistol_Main M806;
    local bool bAllowed;
    local bool bTimerLocked;
    local float LockEnd;

    M806 = Weapon_M806Pistol_Main(Weapon);

    bAllowed = Super.AllowFire();

    if (M806 != None)
    {
        LockEnd = M806.LaserFireLockEndTime;
        bTimerLocked = M806.IsActionLocked();

        if (Level.TimeSeconds < LockEnd + 0.5)
        {
            Log("M806 PRIMARY ALLOW CHECK: Role="$Weapon.Role$
                " NetMode="$Level.NetMode$
                " Time="$Level.TimeSeconds$
                " LockEnd="$LockEnd$
                " TimerLocked="$bTimerLocked$
                " LaserAnim="$M806.bLaserToggleInProgress$
                " Allowed="$bAllowed$
                " Mag="$KFWeapon(Weapon).MagAmmoRemaining);
        }
    }

    return bAllowed;
}

event ModeDoFire()
{
    local name M806FireAnim;
    local bool bCanFire;
    local bool bActionLocked;

    bCanFire = AllowFire();
    bActionLocked = BallisticWeapon(Weapon).IsActionLocked();

    Log("M806 MODE DO FIRE: Role="$Weapon.Role$
        " Time="$Weapon.Level.TimeSeconds$
        " Mag="$KFWeapon(Weapon).MagAmmoRemaining$
        " AllowFire="$bCanFire$
        " ActionLocked="$bActionLocked);

    if (KFWeapon(Weapon) != None && bCanFire)
    {
        bM806LastRound = KFWeapon(Weapon).MagAmmoRemaining == 1;

        if (BallisticWeapon(Weapon).Role == ROLE_Authority && Weapon.Level.NetMode != NM_Standalone)
        {
            if (KFWeap.bAimingRifle)
            {
                if (bM806LastRound)
                    M806FireAnim = 'SightFireOpen';
                else
                    M806FireAnim = 'SightFire';
            }
            else
            {
                if (bM806LastRound)
                    M806FireAnim = 'FireOpen';
                else
                    M806FireAnim = 'Fire';
            }

            BallisticWeapon(Weapon).ClientPlayFireAnimation(M806FireAnim, FireAnimRate, TweenTime, 0);
        }
    }

    Super.ModeDoFire();
}

defaultproperties
{
    DamageType=Class'KFMod.DamTypeDualies'
    DamageMin=45
    DamageMax=50
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_M806_SN.M806Fire'
    StereoFireSoundRef="BWKF_M806_SN.M806Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.25
    RecoilRate=0.1
    maxVerticalRecoilAngle=300
    maxHorizontalRecoilAngle=50
    TweenTime=0.025
    AmmoClass=Class'BW_WD001_KF.Weapon_M806Pistol_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD001_KF.Weapon_M806Pistol_FlashEmitter'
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
	
	BrassClass=Class'BW_WD001_KF.Weapon_M806Pistol_Brass'
}