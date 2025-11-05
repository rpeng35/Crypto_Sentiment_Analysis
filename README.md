# Real-Time Crypto Sentiment Analysis

### CMPT 732 - Fall 2025

## Overview

Tracks Reddit discussions and crypto prices to analyze sentiment trends in real-time.

## Architecture

- Lambda for data extraction
- S3 as data lake
- EMR (Spark) for sentiment analysis
- Streamlit dashboard for visualization

## Setup Instructions

1. `conda env create -f environment.yml`
2. `python data_ingestion/coingecko_pipeline.py`
3. (optional) `aws configure` for S3 access

## Repo Structure

data_ingestion/ → scripts for Reddit & CoinGecko data  
sentiment_analysis/ → Spark + Hugging Face  
dashboard/ → Streamlit web app  
docs/ → report, diagrams, proposal
