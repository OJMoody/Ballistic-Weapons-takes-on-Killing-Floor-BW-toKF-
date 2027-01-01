//=============================================================================
// Weapon_HVCLightningGun_RedLightningIE.
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2006 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_HVCLightningGun_RedLightningIE extends BallisticEmitter
	placeable;

simulated event PreBeginPlay()
{
	if ( !FastTrace(Location + Vector(Rotation)*8 ,Level.GetLocalPlayerController().ViewTarget.Location) )
		Emitters[0].ZTest = true;
	Super.PreBeginPlay();
}

simulated function SetChargePower(float Power)
{
    local float Scale;

    Scale = 0.5 + FClamp(Power, 0.0, 1.0) * 1.5;

    // Emitter 0 - central flash.
    Emitters[0].SizeScale[0].RelativeSize = 2.0 * Scale;
    Emitters[0].SizeScale[1].RelativeSize = 1.0 * Scale;
    Emitters[0].SizeScale[2].RelativeSize = 1.0 * Scale;

    // Emitter 1 - main lightning beam.
    Emitters[1].StartSizeRange.X.Min = 20.0 * Scale;
    Emitters[1].StartSizeRange.X.Max = 35.0 * Scale;
    Emitters[1].StartSizeRange.Y.Min = 20.0 * Scale;
    Emitters[1].StartSizeRange.Y.Max = 35.0 * Scale;
    Emitters[1].StartSizeRange.Z.Min = 20.0 * Scale;
    Emitters[1].StartSizeRange.Z.Max = 35.0 * Scale;

    // Emitter 2 - sparks.
    Emitters[2].StartSizeRange.X.Min = 35.0 * Scale;
    Emitters[2].StartSizeRange.X.Max = 45.0 * Scale;
    Emitters[2].StartSizeRange.Y.Min = 35.0 * Scale;
    Emitters[2].StartSizeRange.Y.Max = 45.0 * Scale;
    Emitters[2].StartSizeRange.Z.Min = 35.0 * Scale;
    Emitters[2].StartSizeRange.Z.Max = 45.0 * Scale;

    // Emitter 3 - electrical shock effect.
    Emitters[3].StartSizeRange.X.Min = 250.0 * Scale;
    Emitters[3].StartSizeRange.X.Max = 250.0 * Scale;
    Emitters[3].StartSizeRange.Y.Min = 250.0 * Scale;
    Emitters[3].StartSizeRange.Y.Max = 250.0 * Scale;
    Emitters[3].StartSizeRange.Z.Min = 250.0 * Scale;
    Emitters[3].StartSizeRange.Z.Max = 250.0 * Scale;
}

defaultproperties
{
     Begin Object Class=SpriteEmitter Name=SpriteEmitter2
         UseColorScale=True
         FadeOut=True
         RespawnDeadParticles=False
         ZTest=False
         UseSizeScale=True
         UseRegularSizeScale=False
         UniformSize=True
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=0.135714,Color=(R=64,A=255))
         ColorScale(2)=(RelativeTime=0.260714,Color=(B=192,G=192,R=255,A=255))
         ColorScale(3)=(RelativeTime=0.385714,Color=(R=64,A=255))
         ColorScale(4)=(RelativeTime=0.510714,Color=(B=128,G=128,R=255,A=255))
         ColorScale(5)=(RelativeTime=1.000000,Color=(R=255,A=255))
         FadeOutStartTime=0.224000
         CoordinateSystem=PTCS_Relative
         MaxParticles=1
         SizeScale(0)=(RelativeSize=2.000000)
         SizeScale(1)=(RelativeTime=0.170000,RelativeSize=1.000000)
         SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
         InitialParticlesPerSecond=5000.000000
         Texture=Texture'BWKF_Core_T.Particles.FlareB2'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.800000,Max=0.800000)
     End Object
     Emitters(0)=SpriteEmitter'Weapon_HVCLightningGun_RedLightningIE.SpriteEmitter2'

     Begin Object Class=BeamEmitter Name=BeamEmitter4
         BeamDistanceRange=(Min=250.000000,Max=250.000000)
         DetermineEndPointBy=PTEP_Distance
         LowFrequencyNoiseRange=(Y=(Min=-50.000000,Max=50.000000),Z=(Min=-50.000000,Max=50.000000))
         HighFrequencyNoiseRange=(Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
         UseColorScale=True
         FadeOut=True
         RespawnDeadParticles=False
         UseSizeScale=True
         UseRegularSizeScale=False
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=0.303571,Color=(B=64,G=64,R=255,A=255))
         ColorScale(2)=(RelativeTime=1.000000,Color=(R=255,A=255))
         FadeOutStartTime=0.216000
         CoordinateSystem=PTCS_Relative
         MaxParticles=12
         SizeScale(0)=(RelativeSize=0.500000)
         SizeScale(1)=(RelativeTime=0.250000,RelativeSize=1.000000)
         SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=20.000000,Max=35.000000),Y=(Min=20.000000,Max=35.000000),Z=(Min=20.000000,Max=35.000000))
         InitialParticlesPerSecond=20.000000
         Texture=Texture'BWKF_Core_T.Effects.HotBolt04aw'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.800000,Max=0.800000)
         StartVelocityRange=(X=(Min=0.500000,Max=0.500000),Y=(Min=-4.000000,Max=4.000000),Z=(Min=-4.000000,Max=4.000000))
     End Object
     Emitters(1)=BeamEmitter'Weapon_HVCLightningGun_RedLightningIE.BeamEmitter4'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter3
         UseDirectionAs=PTDU_Up
         UseColorScale=True
         FadeOut=True
         RespawnDeadParticles=False
         SpinParticles=True
         UniformSize=True
         AutomaticInitialSpawning=False
         UseRandomSubdivision=True
         Acceleration=(Z=-200.000000)
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=0.328571,Color=(B=64,G=64,R=255,A=255))
         ColorScale(2)=(RelativeTime=1.000000,Color=(R=255,A=255))
         FadeOutStartTime=0.082000
         CoordinateSystem=PTCS_Relative
         MaxParticles=28
         DetailMode=DM_SuperHigh
         StartLocationOffset=(X=10.000000)
         StartLocationRange=(Y=(Min=-10.000000,Max=10.000000),Z=(Min=-10.000000,Max=10.000000))
         StartSpinRange=(X=(Min=0.250000,Max=0.250000))
         StartSizeRange=(X=(Min=35.000000,Max=45.000000),Y=(Min=35.000000,Max=45.000000),Z=(Min=35.000000,Max=45.000000))
         InitialParticlesPerSecond=40.000000
         Texture=Texture'BWKF_Core_T.Particles.SparkA1'
         TextureUSubdivisions=2
         TextureVSubdivisions=2
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.200000,Max=0.200000)
         StartVelocityRange=(X=(Min=200.000000,Max=2000.000000),Y=(Min=-400.000000,Max=400.000000),Z=(Min=-400.000000,Max=400.000000))
     End Object
     Emitters(2)=SpriteEmitter'Weapon_HVCLightningGun_RedLightningIE.SpriteEmitter3'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter4
         UseDirectionAs=PTDU_Forward
         UseColorScale=True
         FadeOut=True
         FadeIn=True
         RespawnDeadParticles=False
         UseSizeScale=True
         UseRegularSizeScale=False
         UniformSize=True
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=0.178571,Color=(B=128,G=128,R=255,A=255))
         ColorScale(2)=(RelativeTime=1.000000,Color=(R=255,A=255))
         ColorMultiplierRange=(X=(Min=0.700000,Max=0.700000),Y=(Min=0.700000,Max=0.700000),Z=(Min=0.700000,Max=0.700000))
         FadeOutStartTime=0.024000
         FadeInEndTime=0.024000
         CoordinateSystem=PTCS_Relative
         MaxParticles=4
         StartLocationOffset=(X=10.000000)
         SizeScale(0)=(RelativeSize=0.100000)
         SizeScale(1)=(RelativeTime=0.610000,RelativeSize=0.800000)
         SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=250.000000,Max=250.000000),Y=(Min=250.000000,Max=250.000000),Z=(Min=250.000000,Max=250.000000))
         InitialParticlesPerSecond=8.000000
         Texture=Texture'BWKF_Core_T.Particles.ElectroShock'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.400000,Max=0.400000)
         StartVelocityRange=(X=(Min=1.000000,Max=1.000000))
     End Object
     Emitters(3)=SpriteEmitter'Weapon_HVCLightningGun_RedLightningIE.SpriteEmitter4'

     AutoDestroy=True
}