
#include "Main.h"
#include "RenderManager.h"
#include "Tree.h"

Tree::Tree()
{
	RenderManager* renderManager = RenderManager::GetInstance();

	m_Model.Load("Asset\\branch.obj");

	m_TextureNormal = renderManager->LoadTexture("Asset\\field004 2.dds");
	m_TextureARM = renderManager->LoadTexture("Asset\\field004 2.dds");

	m_Position = { 0.0f, 0.0f, 0.0f };
	m_Rotation = { 0.0f, 0.0f, 0.0f };
	m_Scale = { 1.0f, 1.0f, 1.0f };

}

void Tree::Update()
{
	//m_Rotation.y += 0.01f;
}

void Tree::Draw()
{
	RenderManager* renderManager = RenderManager::GetInstance();


	XMMATRIX world = XMMatrixIdentity();
	world *= XMMatrixScaling(m_Scale.x, m_Scale.y, m_Scale.z);
	world *= XMMatrixRotationRollPitchYaw(m_Rotation.x, m_Rotation.y, m_Rotation.z);
	world *= XMMatrixTranslation(m_Position.x, m_Position.y, m_Position.z);

	OBJECT_CONSTANT constant{};
	XMStoreFloat4x4(&constant.World, XMMatrixTranspose(world));

	renderManager->SetConstant(RenderManager::CONSTANT_TYPE::OBJECT, &constant, sizeof(constant));


	//パイプライン設定
	//renderManager->SetPipelineState("Lit");

/*
	//マテリアル設定
	{
		SUBSET_CONSTANT constant{};
		constant.Material.Metallic = 0.0f;
		constant.Material.Roughness = 0.3f;
		constant.Material.Specular = 0.1f;

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::SUBSET,
			&constant, sizeof(constant));
	}
*/

//テクスチャ設定
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::NORMAL, m_TextureNormal.get());
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::MATERIAL, m_TextureARM.get());

	m_Model.Draw(true);

	DrawChild(world, 5);

}

void Tree::DrawChild(XMMATRIX parentWorld, int Level)
{
	int maxLevel = Level;
	Level--;

	RenderManager* renderManager = RenderManager::GetInstance();

	{
		XMMATRIX world = XMMatrixIdentity();
		world *= XMMatrixScaling(1.0f, 1.0f * (0.7f * (maxLevel - Level)), 1.0f);
		world *= XMMatrixRotationRollPitchYaw(0.0f, 0.0f + 0.5f * Level, 0.5f);
		world *= XMMatrixTranslation(0.0f, 2.0f, 0.0f);
		world *= parentWorld;

		OBJECT_CONSTANT constant{};
		XMStoreFloat4x4(&constant.World, XMMatrixTranspose(world));

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::OBJECT, &constant, sizeof(constant));

		m_Model.Draw(true);

		if (Level > 0)
		{
			DrawChild(world, Level);
		}
	}
	{
		XMMATRIX world = XMMatrixIdentity();
		world *= XMMatrixScaling(1.0f, 1.0f * (0.7f * (maxLevel - Level)), 1.0f);
		world *= XMMatrixRotationRollPitchYaw(0.0f, 0.0f + 0.5f * Level, -0.5f);
		world *= XMMatrixTranslation(0.0f, 2.0f, 0.0f);
		world *= parentWorld;

		OBJECT_CONSTANT constant{};
		XMStoreFloat4x4(&constant.World, XMMatrixTranspose(world));

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::OBJECT, &constant, sizeof(constant));

		m_Model.Draw(true);

		if (Level > 0)
		{
			DrawChild(world, Level);
		}
	}
}
