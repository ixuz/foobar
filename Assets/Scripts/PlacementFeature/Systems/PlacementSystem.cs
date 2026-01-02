using Unity.Burst;
using Unity.Entities;
using UnityEngine;
using Unity.Transforms;
using Unity.Mathematics;

[BurstCompile]
[UpdateInGroup(typeof(SimulationSystemGroup))]
[UpdateBefore(typeof(TransformSystemGroup))]
[UpdateAfter(typeof(MouseInputSystem))]
public partial struct PlacementSystem : ISystem
{
    public void OnUpdate(ref SystemState state)
    {
        if (!SystemAPI.TryGetSingleton<PlacementPrefabComponent>(out var prefabData))
            return;

        var entityManager = state.EntityManager;

        foreach (var clickEvent in SystemAPI.Query<RefRO<MouseClickEventComponent>>())
        {
            Entity instance = entityManager.Instantiate(prefabData.prefab);
            int2 coordinate = clickEvent.ValueRO.coordinate;
            float3 position = new float3(coordinate.x, 0, coordinate.y);
            entityManager.SetComponentData(instance, LocalTransform.FromPosition(position));

            Debug.Log($"Prefab instantiated at {coordinate}");
        }

        // Clean up
        var ecb = new EntityCommandBuffer(Unity.Collections.Allocator.Temp);
        foreach (var (clickEvent, entity) in SystemAPI.Query<RefRO<MouseClickEventComponent>>().WithEntityAccess())
        {
            ecb.DestroyEntity(entity);
        }
        ecb.Playback(entityManager);
        ecb.Dispose();
    }
}
