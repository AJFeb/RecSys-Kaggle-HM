import torch
from torch.utils.data import Dataset

class RecommendationDataset(Dataset):
    def __init__(self, data, user_inputs, item_inputs):
        self.data = data
        self.user_inputs = user_inputs
        self.item_inputs = item_inputs

    def __len__(self):
        return len(self.data)

    def __getitem__(self, idx):
        row = self.data.iloc[idx]
        customer_id, article_id, label = row['customer_id'], row['article_id'], row['label']

        user_cat_features = self.user_inputs["categorical_features"][customer_id]
        user_dense_features = self.user_inputs["dense_features"][customer_id]
        item_cat_features = self.item_inputs["categorical_features"][article_id]
        item_dense_features = self.item_inputs["dense_features"][article_id]

        return {
            "user_cat_features": user_cat_features,
            "user_dense_features": user_dense_features,
            "item_cat_features": item_cat_features,
            "item_dense_features": item_dense_features,
            "label": torch.tensor(label, dtype=torch.float32),
        }