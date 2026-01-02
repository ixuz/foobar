using Unity.Entities;

public class PlacementPrefabBaker : Baker<PlacementPrefabAuthoring>
{
    public override void Bake(PlacementPrefabAuthoring placementPrefab)
    {
        Entity entity = GetEntity(TransformUsageFlags.None);
        Entity prefabEntity = GetEntity(placementPrefab.prefab, TransformUsageFlags.Renderable);
        AddComponent(entity, new PlacementPrefabComponent { prefab = prefabEntity });
    }
}
