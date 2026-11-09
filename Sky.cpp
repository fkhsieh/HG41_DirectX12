
#include "Main.h"
#include "RenderManager.h"
#include "Sky.h"

Sky::Sky()
{
	RenderManager* renderManager = RenderManager::GetInstance();

	m_Model.Load("Asset\\sky.obj");
	m_Texture = renderManager->LoadTexture("Asset\\charolettenbrunn_park_2k.dds");

	m_Position = { 0.0f, 0.0f, 0.0f };
	m_Rotation = { 0.0f, 0.0f, 0.0f };
	m_Scale = { 100.0f, 100.0f, 100.0f };

}

void Sky::Update()
{
	m_Rotation.y += 0.01f;
}

void Sky::Draw()
{
	RenderManager* renderManager = RenderManager::GetInstance();

	//マトリクス設定
	{
		XMMATRIX world = XMMatrixIdentity();
		world *= XMMatrixScaling(m_Scale.x, m_Scale.y, m_Scale.z);
		world *= XMMatrixRotationRollPitchYaw(m_Rotation.x, m_Rotation.y, m_Rotation.z);
		world *= XMMatrixTranslation(m_Position.x, m_Position.y, m_Position.z);

		OBJECT_CONSTANT constant{};
		XMStoreFloat4x4(&constant.World, XMMatrixTranspose(world));

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::OBJECT, &constant, sizeof(constant));
	}

	//パイプライン設定
	//renderManager->SetPipelineState("Lit");


	//マテリアル設定
	{
		SUBSET_CONSTANT constant{};
		constant.Material.Metallic = 0.0f;
		constant.Material.Roughness = 0.3f;
		constant.Material.Specular = 0.1f;
		constant.Material.Lit = FALSE;

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::SUBSET,
			&constant, sizeof(constant));
	}

	//テクスチャ設定
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::BASE_COLOR,
		m_Texture.get());

	m_Model.Draw(false);

}
