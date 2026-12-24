class Weapon_M925Machinegun_PrimaryFire extends BallisticInstantFire;

simulated event ModeDoFire()
{
    Super.ModeDoFire();

    if (BallisticMachinegun(Weapon) != None)
        BallisticMachinegun(Weapon).SetBeltVisibility(BallisticMachinegun(Weapon).MagAmmoRemaining);
}

defaultproperties
{
    DamageType=Class'KFMod.DamTypeAK47AssaultRifle'
    DamageMin=90
    DamageMax=100
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=SoundGroup'BWKF_WD002_M925_SN.M925.M925-Fire'
    StereoFireSoundRef="BWKF_WD002_M925_SN.M925.M925-Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.22
    RecoilRate=0.1
    maxVerticalRecoilAngle=1200
    maxHorizontalRecoilAngle=1000
    TweenTime=0.025
    AmmoClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_M925Machinegun_FlashEmitter'
    aimerror=60.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=False
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Brass'
    bRandomPitchFireSound=false
}