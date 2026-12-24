class Weapon_GRS9Pistol_PrimaryFire extends BallisticInstantFire;


//=============================================================================
// GRS9 ANIMATION STATE
//=============================================================================

var bool bGRS9LastRound;


//=============================================================================
// FIRE ANIMATION
//=============================================================================

function PlayFiring()
{
    local name SavedFireAnim;
    local name SavedFireAimedAnim;

    SavedFireAnim = FireAnim;
    SavedFireAimedAnim = FireAimedAnim;

    if (Weapon.Level.NetMode == NM_Client)
    {
        bSkipFireAnimation = true;
    }
    else
    {
        if (bGRS9LastRound)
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


//=============================================================================
// FIRE
//=============================================================================

event ModeDoFire()
{
    local name GRS9FireAnim;
    local bool bCanFire;

    bCanFire = AllowFire();

    if (KFWeapon(Weapon) != None && bCanFire)
    {
        // The final round is the shot fired with one round remaining.
        bGRS9LastRound = KFWeapon(Weapon).MagAmmoRemaining == 1;

        if (BallisticWeapon(Weapon).Role == ROLE_Authority && Weapon.Level.NetMode != NM_Standalone)
        {
            if (KFWeapon(Weapon).bAimingRifle)
            {
                if (bGRS9LastRound)
                    GRS9FireAnim = 'SightFireOpen';
                else
                    GRS9FireAnim = 'SightFire';
            }
            else
            {
                if (bGRS9LastRound)
                    GRS9FireAnim = 'FireOpen';
                else
                    GRS9FireAnim = 'Fire';
            }

            BallisticWeapon(Weapon).ClientPlayFireAnimation(GRS9FireAnim, FireAnimRate, TweenTime, 0);
        }
    }

    Super.ModeDoFire();
}


defaultproperties
{
    DamageType=Class'KFMod.DamTypeMP5M'
    DamageMin=40
    DamageMax=50
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Fire'
    StereoFireSoundRef="BWKF_WD004_GRS9_SN.GRS9.Glk-Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.14
    RecoilRate=0.05
    maxVerticalRecoilAngle=400
    maxHorizontalRecoilAngle=100
    TweenTime=0.025
    AmmoClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_FlashEmitter'
    aimerror=30.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=False
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_Brass'
    bRandomPitchFireSound=false
}