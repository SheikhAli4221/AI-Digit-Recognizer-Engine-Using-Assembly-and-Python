from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression
import numpy as np

# 1. Dataset Load (8x8 pixels per digit)
print("Loading 8x8 Digit Dataset...")
digits = load_digits()
X = digits.data
y = digits.target

# 2. Train the AI Model (Logistic Regression)
print("Training AI Model...")
model = LogisticRegression(max_iter=5000, solver='lbfgs')
model.fit(X, y)
print(f"Model Accuracy: {model.score(X, y) * 100:.2f}%\n")

# 3. Extract & Scale Weights (Float to Integer for Assembly)
# Scaling factor: Multiply by 100 so 0.25 becomes 25
scaling_factor = 100
weights_int = np.round(model.coef_ * scaling_factor).astype(int)
biases_int = np.round(model.intercept_ * scaling_factor).astype(int)

# 4. Generate Assembly Syntax (DW - Define Word)
print("==================================================")
print(" COPY THIS INTO YOUR ASSEMBLY .DATA SEGMENT ")
print("==================================================\n")

print("; AI Model Weights (10 digits x 64 pixels = 640 words)")
for digit in range(10):
    # Assembly lines shouldn't be too long, so we break them
    weights = weights_int[digit]
    
    # We use DW (Define Word) because values can be negative or > 255
    print(f"weight_{digit} DW ", end="")
    print(", ".join(map(str, weights[:16])))
    print(f"          DW ", end="")
    print(", ".join(map(str, weights[16:32])))
    print(f"          DW ", end="")
    print(", ".join(map(str, weights[32:48])))
    print(f"          DW ", end="")
    print(", ".join(map(str, weights[48:64])))
    print("")

print("; AI Model Biases (1 per digit)")
print(f"biases DW {', '.join(map(str, biases_int))}")