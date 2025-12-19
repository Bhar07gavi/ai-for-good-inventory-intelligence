📦 AI for Good – Inventory Intelligence System

An AI-for-Good inventory intelligence platform built on Snowflake to prevent stock-outs and reduce wastage of essential medicines and food across hospitals, NGOs, and public distribution systems.

🚩 Problem Statement

Hospitals, NGOs, and public distribution systems frequently face:

Sudden stock-outs of life-saving medicines and essential food items

Overstocking that leads to expiry and wastage

Fragmented inventory data spread across multiple systems

Reactive decision-making due to lack of real-time visibility

These challenges result in delayed response, inefficient procurement, and risk to public welfare.

💡 Solution Overview

This project delivers a unified inventory intelligence system that continuously monitors stock health and provides early, actionable insights.

The system:

Consolidates daily inventory data into a single analytics layer

Calculates stock health using consumption trends and supplier lead times

Visualizes inventory status via a location × item heatmap

Predicts stock-out risk before shortages occur

Generates automated alerts for high-risk items

Recommends reorder quantities and priorities for procurement teams

The solution is scalable, explainable, and designed for real-world adoption.

🧠 Key Features

📊 Inventory Health Heatmap
Visual status by location and item (CRITICAL / LOW / OK / OVERSTOCK)

⚡ Action Priority List
Top items requiring immediate procurement attention

⏳ Stock-Out Countdown
Predictive view of days remaining before stock-out

🚨 Automated Alerts
Generated using Snowflake Tasks without manual monitoring

📦 Reorder Recommendations
Calculated reorder quantities with CSV export for execution

📈 Large Realistic Dataset
Multi-location, multi-item, multi-day simulated data

🧩 Explainable Logic
Fully SQL-based calculations with transparent rules

🏗️ Architecture

Data Layer

Daily stock data (opening, received, issued, closing)

Supplier lead times and expiry indicators

Analytics Layer

Snowflake SQL & Worksheets

Dynamic Tables for auto-refreshing calculations

Risk scoring and reorder logic

Automation Layer

Snowflake Tasks for scheduled alert generation

Visualization Layer

Snowflake-native Streamlit dashboard

🛠️ Technology Stack

Snowflake SQL

Snowflake Dynamic Tables

Snowflake Tasks

Snowflake Streamlit

Snowflake GENERATOR (for realistic data simulation)
