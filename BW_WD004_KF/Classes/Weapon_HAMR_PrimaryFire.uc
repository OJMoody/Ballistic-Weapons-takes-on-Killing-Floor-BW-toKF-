class Weapon_HAMR_PrimaryFire extends BallisticShotgunFire;

var() name LastSightShotAnim;

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local name HAMRFireAnim;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.Role == ROLE_Authority
        && BW.Level.NetMode != NM_Standalone && AllowFire())
    {
        // Select the appropriate firing animation.
        if (KFWeap != None && KFWeap.bAimingRifle)
        {
            if (BW.MagAmmoRemaining == 1 && LastSightShotAnim != '')
                HAMRFireAnim = LastSightShotAnim;
            else if (Weapon.HasAnim(FireAimedAnim))
                HAMRFireAnim = FireAimedAnim;
            else
                HAMRFireAnim = FireAnim;
        }
        else if (BW.MagAmmoRemaining == 1 && LastShotAnim != '')
            HAMRFireAnim = LastShotAnim;
        else
            HAMRFireAnim = FireAnim;

        BW.ClientPlayFireAnimation(HAMRFireAnim, FireAnimRate, TweenTime, 0);
    }

    Super.ModeDoFire();
}

function PlayFiring()
{
    local BallisticWeapon BW;
    local name HAMRFireAnim;

    BW = BallisticWeapon(Weapon);

    if (BW == None)
    {
        Super.PlayFiring();
        return;
    }

    // Prevent the inherited function from choosing the wrong final-shot animation.
    bSkipFireAnimation = true;
    Super.PlayFiring();
    bSkipFireAnimation = false;

    // Select the correct HAMR firing animation.
    if (KFWeap != None && KFWeap.bAimingRifle)
    {
        if (BW.MagAmmoRemaining <= 0 && LastSightShotAnim != '')
            HAMRFireAnim = LastSightShotAnim;
        else if (Weapon.HasAnim(FireAimedAnim))
            HAMRFireAnim = FireAimedAnim;
        else
            HAMRFireAnim = FireAnim;
    }
    else if (BW.MagAmmoRemaining <= 0 && LastShotAnim != '')
        HAMRFireAnim = LastShotAnim;
    else
        HAMRFireAnim = FireAnim;

    // Play the selected animation locally.
    if (Weapon.Mesh != None && Weapon.HasAnim(HAMRFireAnim))
    {
        if (BW.MagAmmoRemaining <= 0)
            Weapon.PlayAnim(HAMRFireAnim, LastShotAnimRate, TweenTime);
        else
            Weapon.PlayAnim(HAMRFireAnim, FireAnimRate, TweenTime);
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    AmmoClass=Class'BW_WD004_KF.Weapon_HAMR_Ammo'
    ProjectileClass=Class'BW_WD004_KF.Weapon_HAMR_Projectile'
    FlashEmitterClass=Class'BW_WD004_KF.Weapon_HAMR_FlashEmitter'

    KickMomentum=(X=-45.000000,Z=10.000000)
    ProjPerFire=1
    AmmoPerFire=1
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSoundRef="BWKF_WD004_HAMR_SN.HAMR.Art-Fire"
    StereoFireSoundRef="BWKF_WD004_HAMR_SN.Art-Fire"
    NoAmmoSoundRef="KF_PumpSGSnd.SG_DryFire"
    FireRate=1.6
    FireAnimRate=1.0
    BotRefireRate=0.200000
    aimerror=1.000000
    Spread=30.0
    maxVerticalRecoilAngle=2500
    maxHorizontalRecoilAngle=900

    FireAimedAnim=SightFire
    LastSightShotAnim=SightFireEmpty
    LastShotAnim=FireEmpty
    LastShotAnimRate=1.0

    //** View shake **//
    ShakeOffsetMag=(X=6.0,Y=2.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=3.0
    ShakeRotMag=(X=50.0,Y=50.0,Z=400.0)
    ShakeRotRate=(X=12500.0,Y=12500.0,Z=12500.0)
    ShakeRotTime=5.0
    bWaitForRelease=True
    bRandomPitchFireSound=false

    BrassClass=Class'BW_WD004_KF.Weapon_HAMR_Brass'
    bBrassOnCock=True
}