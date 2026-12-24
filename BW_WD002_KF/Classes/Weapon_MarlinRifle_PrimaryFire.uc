class Weapon_MarlinRifle_PrimaryFire extends BallisticInstantFire;

var name MarlinFireAnim;

simulated function PlayFiring()
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW != None)
    {
        if (BW.MagAmmoRemaining <= 0)
        {
            // Final round.
            if (KFWeap.bAimingRifle)
            {
                FireAimedAnim = 'SightFireEmpty';
                FireAnim = 'FireEmpty';
            }
            else
                FireAnim = 'FireEmpty';
        }
        else
        {
            // Normal shots.
            FireAimedAnim = 'SightFire';

            if (!KFWeap.bAimingRifle)
            {
                if (FRand() < 0.5)
                    FireAnim = 'Fire1';
                else
                    FireAnim = 'Fire2';
            }
        }
    }

    Super.PlayFiring();
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.Role == ROLE_Authority
        && BW.Level.NetMode != NM_Standalone && AllowFire())
    {
        if (BW.MagAmmoRemaining == 1)
        {
            if (KFWeap != None && KFWeap.bAimingRifle)
                MarlinFireAnim = 'SightFireEmpty';
            else
                MarlinFireAnim = 'FireEmpty';
        }
        else if (KFWeap != None && KFWeap.bAimingRifle)
            MarlinFireAnim = 'SightFire';
        else if (Rand(2) == 0)
            MarlinFireAnim = 'Fire1';
        else
            MarlinFireAnim = 'Fire2';

        BW.ClientPlayFireAnimation(MarlinFireAnim, FireAnimRate, TweenTime, 0);
    }

    Super.ModeDoFire();
}

defaultproperties
{
    DamageType=Class'KFMod.DamTypeWinchester'
    DamageMin=75
    DamageMax=90
    Momentum=10000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Fire'
    StereoFireSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.7
    FireAnimRate=1.0
    RecoilRate=0.1
    maxVerticalRecoilAngle=900
    maxHorizontalRecoilAngle=300
    TweenTime=0.025
    AmmoClass=Class'BW_WD002_KF.Weapon_MarlinRifle_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_MarlinRifle_FlashEmitter'
    aimerror=60.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD002_KF.Weapon_MarlinRifle_Brass'
    bRandomPitchFireSound=False
    bWaitForRelease=True
	bBrassOnCock=True
}