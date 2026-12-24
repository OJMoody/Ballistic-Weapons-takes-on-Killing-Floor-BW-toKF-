//=============================================================================
// Weapon_A48EliteSkrithPistol_BeamTracer.
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2005 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_A48EliteSkrithPistol_BeamTracer extends BCTraceEmitter;

simulated function Initialize(float Distance, optional float Power)
{
    Power = Power / 255;

    Emitters[2].StartSizeRange.X.Min += 0.400000 * Power;
    Emitters[2].StartSizeRange.X.Max += 0.800000 * Power;
    Emitters[2].StartSizeRange.Y.Min += 0.400000 * Power;
    Emitters[2].StartSizeRange.Y.Max += 0.800000 * Power;
    Emitters[2].StartSizeRange.Z.Min += 0.400000 * Power;
    Emitters[2].StartSizeRange.Z.Max += 0.800000 * Power;

    BeamEmitter(Emitters[0]).SizeScale[0].RelativeSize = 0.200000 * Power;
    BeamEmitter(Emitters[0]).SizeScale[1].RelativeSize = Power;
    BeamEmitter(Emitters[1]).SizeScale[1].RelativeSize = Power;
}

defaultproperties
{
     Begin Object Class=BeamEmitter Name=BeamEmitter0
         BeamDistanceRange=(Min=5000.000000,Max=5000.000000)
         DetermineEndPointBy=PTEP_Distance
         BeamTextureUScale=16.000000
         FadeOut=True
         RespawnDeadParticles=False
         UseSizeScale=True
         UseRegularSizeScale=False
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         ColorMultiplierRange=(X=(Min=8.000000,Max=0.800000),Y=(Min=2.000000,Max=0.400000),Z=(Min=0.000000,Max=0.200000))
         FadeOutStartTime=0.200000
         CoordinateSystem=PTCS_Relative
         MaxParticles=1
         SizeScale(0)=(RelativeSize=0.100000)
         SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=7.000000,Max=7.000000),Y=(Min=7.000000,Max=7.000000),Z=(Min=7.000000,Max=7.000000))
         InitialParticlesPerSecond=50000.000000
         Texture=Texture'BWKF_Core_T.GunFire.RailSmokeCore'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.650000,Max=0.650000)
         StartVelocityRange=(X=(Min=1.000000,Max=1.000000))
     End Object
     Emitters(0)=BeamEmitter'Weapon_A48EliteSkrithPistol_BeamTracer.BeamEmitter0'

     Begin Object Class=BeamEmitter Name=BeamEmitter1
         BeamDistanceRange=(Min=5000.000000,Max=5000.000000)
         DetermineEndPointBy=PTEP_Distance
         BeamTextureUScale=16.000000
         FadeOut=True
         RespawnDeadParticles=False
         UseSizeScale=True
         UseRegularSizeScale=False
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         Opacity=0.350000
         FadeOutStartTime=0.018000
         CoordinateSystem=PTCS_Relative
         MaxParticles=1
         SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=15.000000,Max=15.000000),Y=(Min=15.000000,Max=15.000000),Z=(Min=15.000000,Max=15.000000))
         InitialParticlesPerSecond=50000.000000
         Texture=Texture'BWKF_WD002_A42_T.A42E.A48Beam'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.175000,Max=0.175000)
         StartVelocityRange=(X=(Min=1.000000,Max=1.000000))
     End Object
     Emitters(1)=BeamEmitter'Weapon_A48EliteSkrithPistol_BeamTracer.BeamEmitter1'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter1
         FadeOut=True
         RespawnDeadParticles=False
         SpinParticles=True
         UniformSize=True
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         Opacity=0.530000
         FadeOutStartTime=0.350000
         CoordinateSystem=PTCS_Relative
         MaxParticles=100
         SpinsPerSecondRange=(X=(Max=6.000000))
         StartSpinRange=(X=(Max=1.000000))
         StartSizeRange=(X=(Min=4.000000,Max=8.000000),Y=(Min=4.000000,Max=8.000000),Z=(Min=4.000000,Max=8.000000))
         InitialParticlesPerSecond=50000.000000
         Texture=Texture'BWKF_WD002_A42_T.A42E.A48Flare'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=1.000000,Max=1.000000)
         StartVelocityRange=(X=(Max=8000.000000))
     End Object
     Emitters(2)=SpriteEmitter'Weapon_A48EliteSkrithPistol_BeamTracer.SpriteEmitter1'

}