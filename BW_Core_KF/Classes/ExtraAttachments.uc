class ExtraAttachments extends Actor
    abstract
    HideDropDown
    CacheExempt;

var array<Material> OriginalSkins;
var bool bOriginalSkinsCached;

//=============================================================================
// EXTRA ATTACHMENT CAMOS
//=============================================================================

simulated function CacheOriginalSkins()
{
    if (bOriginalSkinsCached)
        return;

    OriginalSkins = Skins;
    bOriginalSkinsCached = true;
}

simulated function ApplyExtraCamo(class<BW_Camo> CamoClass)
{
    local int MaterialIndex;
    local Material CamoMaterial;
    local int i;

    CacheOriginalSkins();
    RestoreExtraCamo();

    if (CamoClass == None)
        return;

    for (i = 0; i < CamoClass.default.ExtraAttachmentMaterials.Length; i++)
    {
        MaterialIndex = CamoClass.default.ExtraAttachmentMaterials[i].MaterialIndex;

        if (MaterialIndex < 0)
            continue;

        if (CamoClass.default.ExtraAttachmentMaterials[i].MaterialReference == "")
            continue;

        if (MaterialIndex >= Skins.Length)
            Skins.Length = MaterialIndex + 1;

        CamoMaterial = Material(DynamicLoadObject(
            CamoClass.default.ExtraAttachmentMaterials[i].MaterialReference,
            class'Material',
            true
        ));

        if (CamoMaterial == None)
            continue;

        Skins[MaterialIndex] = CamoMaterial;
    }
}

simulated function RestoreExtraCamo()
{
    if (!bOriginalSkinsCached)
        return;

    Skins = OriginalSkins;
}

defaultproperties
{
}