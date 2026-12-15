---
name: graph-neural-networks-pyg-dgl
title: Graph Neural Networks (PyG/DGL) & Relational Deep Learning
category: ai
weight: 3
summary: Pemodelan data graf & relasional dengan PyTorch Geometric: GCN/GraphSAGE/GATv2/HeteroGNN, mini-batch NeighborLoader, link prediction negatif, dan mitigasi over-smoothing & leakage.
triggers: graph neural network, gnn, pytorch geometric, pyg, dgl, graphsage, gatv2, link prediction, heterognn
---

# Graph Neural Networks (PyG/DGL) & Relational Deep Learning

Banyak masalah dunia nyata secara alami berbentuk graf: jaringan transaksi fraud (user–device–rekening), rekomendasi (user–item), molekul kimia/obat, hingga rantai pasok. GNN memperluas deep learning ke struktur non-Euclidean melalui **Message Passing**: setiap node mengagregasi informasi dari tetangga $k$-hop di sekitarnya.

## 1. Memilih Arsitektur GNN yang Tepat
$$h_v^{(l+1)} = 	ext{UPDATE}\left(h_v^{(l)},\; 	ext{AGGREGATE}_{u \in \mathcal{N}(v)} 	ext{MESSAGE}\left(h_v^{(l)}, h_u^{(l)}, e_{uv}ight)ight)$$
- **GraphSAGE**: pilihan default terbaik untuk **graf besar & induktif** (node baru muncul saat inferensi tanpa retrain); mendukung *neighbor sampling* mini-batch.
- **GATv2 (Graph Attention v2)**: gunakan `GATv2Conv` (BUKAN GAT v1 yang perhatiannya statis!) ketika bobot kepentingan tiap tetangga berbeda drastis dan ingin interpretabilitas *attention weights*.
- **GIN (Graph Isomorphism Network) / GINE (dengan fitur edge)**: pilihan utama untuk **klasifikasi graf/molekul** (ekspresivitas setara uji 1-WL).
- **HeteroGNN (`to_hetero` / HGT / RGCN)**: WAJIB untuk graf multi-entitas & multi-relasi (mis. `(User)-[:BUYS]->(Item)`, `(User)-[:USES]->(Device)`) karena ruang fitur tiap tipe node berbeda.

## 2. Skalabilitas: Mini-Batch Sampling & Over-Smoothing
- **NeighborLoader (PyG)**: pada graf jutaan node, *full-batch GNN* langsung OOM. Gunakan `NeighborLoader(data, num_neighbors=[15, 10], batch_size=1024)` untuk mengekstrak sub-graf 2-hop secara dinamis.
- **Over-Smoothing & Kedalaman Optimal**: menumpuk >3–4 layer GNN standar membuat representasi seluruh node konvergen ke rata-rata yang sama! Untuk sebagian besar tugas node/edge, **2–3 layer** + **Residual Connections** + **LayerNorm** + **MLP pra/pasca-GNN** jauh lebih akurat daripada GNN 10 layer.

## 3. Pola Kritis: Link Prediction & Temporal Leakage
```python
from torch_geometric.transforms import RandomLinkSplit
# WAJIB pisahkan supervision edges dari message-passing edges agar tidak bocor!
transform = RandomLinkSplit(
    num_val=0.1, num_test=0.1, is_undirected=True,
    disjoint_train_ratio=0.3,  # 30% edge train dipakai sebagai label, BUKAN untuk message passing!
    add_negative_train_samples=False  # Sample negatif dinamis per batch
)
train_data, val_data, test_data = transform(data)
```
- **Transductive vs Temporal Split**: pada graf transaksi/sosial yang berevolusi seiring waktu, **JANGAN gunakan `RandomLinkSplit` acak**! Edge masa depan akan membocorkan informasi lewat *message passing* ke masa lalu. Bagi graf secara kronologis ($t < t_{	ext{val}} < t_{	ext{test}}$) atau gunakan **Temporal Graph Networks (TGN)**.
- **Hard Negative Sampling untuk Link Prediction**: mengambil pasangan acak di graf sparse terlalu mudah (AUC palsu 0,99). Evaluasi dengan **Hits@K / MRR** melawan negatif dalam komunitas/kategori yang sama.

## 4. Baseline Wajib Sebelum GNN!
Selalu bandingkan GNN Anda dengan **LightGBM/XGBoost + fitur graf buatan** (*PageRank, degree, clustering coefficient, 1-hop neighbor target/feature aggregations*). Pada data tabular-relasional dengan fitur node sangat kaya, GBDT + fitur graf sering menyamai atau mengalahkan GNN murni dengan latensi inferensi 10× lebih cepat—atau gabungkan embedding GNN sebagai fitur input ke GBDT!

## 5. Standar Output
Berikan skema graf (`HeteroData` / `Data`: tipe node, tipe edge, fitur), justifikasi arsitektur + baseline GBDT, kode PyG lengkap (`NeighborLoader`, `to_hetero` / `GATv2Conv`, anti-leakage split), dan metrik evaluasi sesuai tugas (Macro-F1/PR-AUC untuk node, Hits@K/MRR untuk link, MAE/ROC-AUC untuk graf).
