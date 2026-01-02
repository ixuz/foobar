using Unity.Entities;
using Unity.Mathematics;
using UnityEngine;

public struct MouseClickEventComponent : IComponentData
{
    public int2 coordinate;
}
