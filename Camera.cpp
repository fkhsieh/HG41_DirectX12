#include "Main.h"
#include "RenderManager.h"
#include "Camera.h"
#include <cmath>


Camera::Camera()
{
	m_Position = { -2.0f, 500.5f, 2000.0f };
	m_Target = { 0.0f, 0.8f, 0.0f };
}

void Camera::Update()
{

}


void Camera::Draw()
{
    RenderManager* renderManager = RenderManager::GetInstance();
    SCENE_SETTINGS& settings = renderManager->GetSceneSettings();

    ImGui::SetNextWindowSize(ImVec2(420, 570), ImGuiCond_FirstUseEver);
    if (ImGui::Begin("Scene Controls"))
    {
        ImGui::Text("FPS: %.1f", ImGui::GetIO().Framerate);
        ImGui::Separator();

        if (ImGui::CollapsingHeader("Camera", ImGuiTreeNodeFlags_DefaultOpen))
        {
            ImGui::DragFloat("Move Step", &m_MoveStep, 0.1f, 0.1f, 100.0f, "%.1f");
            ImGui::DragFloat3("Position", &m_Position.x, m_MoveStep);
            ImGui::DragFloat3("Look At", &m_Target.x, m_MoveStep);

            if (ImGui::Button("Overview"))
            {
                m_Position = { -2.0f, 500.5f, 2000.0f };
                m_Target = { 0.0f, 0.8f, 0.0f };
            }
            ImGui::SameLine();
            if (ImGui::Button("Closer"))
            {
                m_Position = { 0.0f, 500.0f, 800.0f };
                m_Target = { 0.0f, 0.0f, 0.0f };
            }
            ImGui::SameLine();
            if (ImGui::Button("Top View"))
            {
                m_Position = { 0.0f, 1800.0f, 1.0f };
                m_Target = { 0.0f, 0.0f, 0.0f };
            }

            ImGui::SliderFloat("FOV (deg)", &m_FovDegrees, 25.0f, 110.0f, "%.0f");
            ImGui::DragFloat("Near Clip", &m_NearClip, 0.01f, 0.01f, 10.0f, "%.2f");
            ImGui::DragFloat("Far Clip", &m_FarClip, 10.0f, 100.0f, 20000.0f, "%.0f");
            if (m_NearClip < 0.01f) m_NearClip = 0.01f;
            if (m_FarClip < m_NearClip + 1.0f) m_FarClip = m_NearClip + 1.0f;
            ImGui::SliderFloat("Exposure", &m_Exposure, 0.1f, 100.0f, "%.1f");
        }

        if (ImGui::CollapsingHeader("Terrain (FBM)", ImGuiTreeNodeFlags_DefaultOpen))
        {
            ImGui::Checkbox("Show Terrain", &settings.ShowTerrain);
            ImGui::SliderInt("Terrain Octaves", &settings.TerrainOctaves, 1, 8);
            ImGui::SliderFloat("Terrain Frequency", &settings.TerrainFrequency,
                0.0001f, 0.01f, "%.4f");
            ImGui::SliderFloat("Terrain Height", &settings.TerrainAmplitude,
                0.0f, 2000.0f, "%.0f");
            ImGui::DragFloat("Terrain Base Y", &settings.TerrainBaseHeight,
                1.0f, -1000.0f, 1000.0f);
            ImGui::ColorEdit3("Terrain Color", &settings.TerrainColor.x);
            if (ImGui::Button("Reset Terrain"))
            {
                settings.TerrainOctaves = 5;
                settings.TerrainFrequency = 0.001f;
                settings.TerrainAmplitude = 1000.0f;
                settings.TerrainBaseHeight = 0.0f;
                settings.TerrainColor = { 1.0f, 1.0f, 1.0f, 1.0f };
            }
        }

        if (ImGui::CollapsingHeader("Water (Animated FBM)", ImGuiTreeNodeFlags_DefaultOpen))
        {
            ImGui::Checkbox("Show Water", &settings.ShowWater);
            ImGui::SameLine();
            ImGui::Checkbox("Pause Waves", &settings.PauseWater);
            ImGui::SliderInt("Water Octaves", &settings.WaterOctaves, 1, 8);
            ImGui::SliderFloat("Water Frequency", &settings.WaterFrequency,
                0.0001f, 0.03f, "%.4f");
            ImGui::SliderFloat("Wave Height", &settings.WaterAmplitude,
                0.0f, 300.0f, "%.0f");
            ImGui::DragFloat("Water Level Y", &settings.WaterLevel,
                1.0f, -1000.0f, 1500.0f);
            ImGui::SliderFloat("Wave Speed X", &settings.WaterSpeedX,
                -2.0f, 2.0f, "%.2f");
            ImGui::SliderFloat("Wave Speed Z", &settings.WaterSpeedZ,
                -2.0f, 2.0f, "%.2f");
            ImGui::ColorEdit3("Water Color", &settings.WaterColor.x);
            if (ImGui::Button("Reset Water"))
            {
                settings.WaterOctaves = 5;
                settings.WaterFrequency = 0.01f;
                settings.WaterAmplitude = 100.0f;
                settings.WaterLevel = 0.0f;
                settings.WaterSpeedX = 0.1f;
                settings.WaterSpeedZ = 0.05f;
                settings.WaterColor = { 0.05f, 0.2f, 0.2f, 1.0f };
                settings.PauseWater = false;
            }
        }
    }
    ImGui::End();

    XMVECTOR eye = XMLoadFloat3(&m_Position);
    XMVECTOR target = XMLoadFloat3(&m_Target);
    if (XMVectorGetX(XMVector3LengthSq(XMVectorSubtract(target, eye))) < 0.0001f)
        target = XMVectorAdd(eye, XMVectorSet(0.0f, 0.0f, 1.0f, 0.0f));

    XMVECTOR up = XMVectorSet(0.0f, 1.0f, 0.0f, 0.0f);
    XMVECTOR direction = XMVector3Normalize(XMVectorSubtract(target, eye));
    if (fabsf(XMVectorGetX(XMVector3Dot(direction, up))) > 0.999f)
        up = XMVectorSet(0.0f, 0.0f, 1.0f, 0.0f);

    XMMATRIX view = XMMatrixLookAtLH(eye, target, up);
    float aspect = static_cast<float>(renderManager->GetBackBufferWidth()) /
                   static_cast<float>(renderManager->GetBackBufferHeight());
    XMMATRIX projection = XMMatrixPerspectiveFovLH(
        XMConvertToRadians(m_FovDegrees), aspect, m_NearClip, m_FarClip);

    CAMERA_CONSTANT constant{};
    XMStoreFloat4x4(&constant.View, XMMatrixTranspose(view));
    XMStoreFloat4x4(&constant.Projection, XMMatrixTranspose(projection));
    constant.Position = { m_Position.x, m_Position.y, m_Position.z, 1.0f };
    constant.Exposure = m_Exposure;

    renderManager->SetConstant(RenderManager::CONSTANT_TYPE::CAMERA,
        &constant, sizeof(constant));
}
