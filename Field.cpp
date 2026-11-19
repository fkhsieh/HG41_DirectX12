
#include "Main.h"
#include "RenderManager.h"
#include "Field.h"


Field::Field()
{
	RenderManager* renderManager = RenderManager::GetInstance();


	m_VertexBuffer = renderManager->CreateVertexBuffer(sizeof(VERTEX_3D), 4);


	//頂点データの書き込み
	VERTEX_3D* buffer{};
	HRESULT hr = m_VertexBuffer->Resource->Map(0, nullptr, (void**)&buffer);
	assert(SUCCEEDED(hr));

	buffer[0].Position = { -10.0f,  0.0f,  10.0f };
	buffer[1].Position = { 10.0f,  0.0f,  10.0f };
	buffer[2].Position = { -10.0f,  0.0f, -10.0f };
	buffer[3].Position = { 10.0f,  0.0f, -10.0f };

	buffer[0].Color = { 1.0f,  1.0f,  1.0f, 1.0f };
	buffer[1].Color = { 1.0f,  1.0f,  1.0f, 1.0f };
	buffer[2].Color = { 1.0f,  1.0f,  1.0f, 1.0f };
	buffer[3].Color = { 1.0f,  1.0f,  1.0f, 1.0f };

	buffer[0].Normal = { 0.0f, 1.0f, 0.0f };
	buffer[1].Normal = { 0.0f, 1.0f, 0.0f };
	buffer[2].Normal = { 0.0f, 1.0f, 0.0f };
	buffer[3].Normal = { 0.0f, 1.0f, 0.0f };

	buffer[0].TexCoord = { 0.0f,  0.0f };
	buffer[1].TexCoord = { 2.0f,  0.0f };
	buffer[2].TexCoord = { 0.0f,  2.0f };
	buffer[3].TexCoord = { 2.0f,  2.0f };

	m_VertexBuffer->Resource->Unmap(0, nullptr);


	//テクスチャ読み込み
	m_TextureColor = renderManager->LoadTexture("Asset\\brick_pavement_03_diff_4k.dds");
	m_TextureNormal = renderManager->LoadTexture("Asset\\brick_pavement_03_nor_dx_4k.dds");
	m_TextureARM = renderManager->LoadTexture("Asset\\brick_pavement_03_arm_4k.dds");

}


void Field::Update()
{

}





void Field::Draw()
{
	RenderManager* renderManager = RenderManager::GetInstance();


	//マトリクス設定
	{
		XMMATRIX world = XMMatrixIdentity();
		OBJECT_CONSTANT constant{};
		XMStoreFloat4x4(&constant.World, XMMatrixTranspose(world));

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::OBJECT, &constant, sizeof(constant));
	}
	
	//マテリアル設定
	{
		SUBSET_CONSTANT constant{};
		constant.Material.Metallic = 0.0f;
		constant.Material.Roughness = 0.3f;
		constant.Material.Specular = 0.1f;
		constant.Material.Lit = TRUE;

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::SUBSET,
									&constant, sizeof(constant));
	}


	//頂点バッファ設定
	renderManager->SetVertexBuffer(m_VertexBuffer.get());

	//テクスチャ設定
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::BASE_COLOR, m_TextureColor.get());
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::NORMAL, m_TextureNormal.get());
	renderManager->SetTexture(RenderManager::TEXTURE_TYPE::MATERIAL, m_TextureARM.get());

	//トポロジ設定
	renderManager->GetGraphicsCommandList()->IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP);

	////パイプライン設定
	//renderManager->SetPipelineState("ProceduralTexture");

	//描画
	renderManager->GetGraphicsCommandList()->DrawInstanced(4, 1, 0, 0);
	
	////パイプライン設定
	//renderManager->SetPipelineState("Geometry");


}
