# recsys

A two-tower deep learning recommender, built in four layers:

1. **PyTorch model**: user and item embedding towers trained on implicit feedback
2. **Databricks / Spark scale-up**: bigger datasets, Delta tables, MLflow tracking
3. **Agentic RAG layer**: grounded explanations and live constraints on top of the ranked list
4. **Deployment**: FastAPI, Docker, AWS ECS/Fargate, GitHub Actions CI/CD

> **Status: work in progress.** The deployment pipeline is proven end to end with a placeholder API. The model itself is still at the data-exploration stage.

## Current status

| Phase | Description | Status |
|---|---|---|
| 0 | Docker/AWS warm-up (FastAPI → Docker → ECR → ECS/Fargate) | ✅ Complete |
| 1 | PyTorch two-tower recommender on MovieLens 100k | 🚧 In progress (EDA done, no model code yet) |
| 2 | Scale-up with Databricks + Spark (RetailRocket or H&M) | ⏳ Not started |
| 3 | Agentic + RAG layer (LangGraph, sentence-transformers, Chroma) | ⏳ Not started |
| 4 | Full deployment with CI/CD | ⏳ Not started |

### Done

- **Deployment path (Phase 0).** A minimal FastAPI app with a `/ping` health check is containerized with a hand-written Dockerfile. The image is pushed to AWS ECR and runs on ECS/Fargate. The public endpoint was verified, then the task was stopped to avoid idle billing. Problems solved along the way:
  - the ECS service-linked role
  - IAM group policy attachment
  - the arm64 vs. amd64 mismatch, fixed by using an ARM64 task definition
  - security group rules
- **MovieLens 100k EDA (Phase 1 setup).**
  - 943 users and 1,682 movies, with **6.3% density**. 93.7% of user-item pairs are unrated, which is why the model uses embeddings and negative sampling.
  - The implicit-feedback label is `rating >= 4`. That gives 55.4% positive and 44.6% negative, which is reasonably balanced.
  - A user × genre average-rating heatmap shows that Documentary, Western and Fantasy are sparse because the catalog has few such movies (50, 27 and 22 titles). This is catalog composition, not user behavior, and it foreshadows cold-start issues.

### In progress / next

- [ ] Ratings-per-user and ratings-per-movie distributions (long-tail check)
- [ ] Negative sampling: draw from each user's *unrated* items, not from low ratings
- [ ] Choose a train/test split (per-user leave-one-out is the likely pick)
- [ ] Move the notebook logic into the repo, starting with `data.py`
- [ ] `model.py`: two embedding towers with a dot-product or MLP score
- [ ] `train.py`: a manually written training loop
- [ ] `evaluate.py`: recall@10 and NDCG@10

### Known gaps

- **Placeholder service.** `main.py` only serves `/` and `/ping`. There is no model or inference code yet.
- **Minimal `requirements.txt`.** Image size and build time need revisiting once the ML dependencies are added.
- **Prototype networking.** The ECS setup is a bare task with a security group rule limited to one IP. Production needs an ECS Service, a load balancer, and a security group locked to the load balancer.
- **Broad IAM permissions.** The deploy user has ECR and ECS full-access policies. A least-privilege policy would be tighter.
- **No CI/CD yet.** The GitHub Actions pipeline (build, test, push to ECR, deploy) is planned for Phase 4.

## Current repo layout

```
recsys/
  main.py            # FastAPI app (/ and /ping)
  Dockerfile         # python:3.12-slim, runs uvicorn on port 8000
  requirements.txt
```

Planned layout once Phase 1 moves out of the notebook:

```
recsys/
  data.py            # loading, preprocessing, negative sampling, split
  model.py           # two-tower model
  train.py           # training loop (argparse for hyperparameters)
  evaluate.py        # recall@k, NDCG@k
  config.py          # hyperparameters
```

## Running the placeholder API

```bash
docker build -t recsys-api .
docker run -p 8000:8000 recsys-api
curl http://127.0.0.1:8000/ping   # {"status": "ok"}
```

Interactive docs are at `http://127.0.0.1:8000/docs`.

## Dataset

[MovieLens 100k](https://files.grouplens.org/datasets/movielens/ml-100k.zip). RetailRocket or H&M are planned for Phase 2.

## Project approach

Every phase must end with something that runs and that I can explain line by line. The working rules are pseudocode before code, asking "why" before "how", retyping reference code by hand, breaking things on purpose to practice debugging, and keeping a build log of decisions.
