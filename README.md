# Real-Time ADS-B Flight Tracking Pipeline
A high-throughput, horizontally scalable data streaming pipeline that ingests live aircraft ADS-B telemetry, processes it concurrently using a distributed message broker, and renders the live positions onto a web-based radar map.

## Architecture Overview
The system decouples data ingestion, processing, and visualization into microservices managed via Docker Compose:

Ruby Producer: Polls live aircraft coordinates from an external ADS-B API and streams JSON events into Apache Kafka.

Apache Kafka (KRaft Mode): Acts as the distributed event streaming backbone, utilizing multiple topic partitions to allow parallel data consumption.

Ruby Consumers (Scaled Group): Multiple concurrent consumer instances load-balance the partition streams. They handle high-volume network ingestion and store the latest aircraft states in an in-memory cache.

Redis Cache: Acts as an ultra-fast, shared-memory state manager. It tracks active flights and utilizes native TTL expiration to automatically prune stale aircraft data.

Ruby Map Writer: A dedicated background worker that reads the global snapshot from Redis once per second and writes it atomically to disk.

Nginx & tar1090 Frontend: An optimized web server delivering a professional, high-performance aviation radar interface that updates dynamically from the shared data payload.

```mermaid
graph TD
    %% Define Node Styles
    classDef producer fill:#ff9999,stroke:#333,stroke-width:2px;
    classDef broker fill:#ffff99,stroke:#333,stroke-width:2px;
    classDef consumer fill:#99ccff,stroke:#333,stroke-width:2px;
    classDef storage fill:#ffcc99,stroke:#333,stroke-width:2px;
    classDef web fill:#b3ffb3,stroke:#333,stroke-width:2px;

    %% Data Source
    API[External ADS-B API] -->|Polls Live Telemetry| P[Ruby Producer]:::producer

    %% Kafka Layer
    P -->|Streams JSON Messages| K1[Kafka Topic: flight-data]:::broker

    %% Parallel Consumption Group
    subgraph Kafka Consumer Group [Consumer Group: tar1090-redis-bridge]
        K1 -->|Partition 0| C1[Ruby Consumer Replica 1]:::consumer
        K1 -->|Partition 1| C2[Ruby Consumer Replica 2]:::consumer
        K1 -->|Partition 2| C3[Ruby Consumer Replica 3]:::consumer
    end

    %% Storage & State Management
    C1 -->|Fast HSET / TTL 60s| R[(Redis Cache State)]:::storage
    C2 -->|Fast HSET / TTL 60s| R
    C3 -->|Fast HSET / TTL 60s| R

    %% Disk Compilation Pipeline
    W[Ruby Map Writer]:::consumer -->|Queries Active Snapshot Every 1s| R
    W -->|Writes Atomically| JSON[aircraft.json]:::storage

    %% Visualization Layer
    subgraph Frontend Delivery [Nginx Web Server Container]
        JSON -->|Served via HTTP AJAX| JS[tar1090 JavaScript Engine]:::web
        UI[tar1090 Web Map View Port] -->|Renders Airplanes| JS
    end

    %% Hyperlink placeholder for screenshots
    class API,UI web;
```

## Tech Stack
Language: Ruby 3.2 (with ruby-kafka and redis gems)

Message Broker: Apache Kafka (Latest KRaft deployment)

State Management: Redis (Alpine-optimized)

Web Server: Nginx (Alpine-optimized)

Frontend Canvas: tar1090 (JavaScript/HTML5 aviation radar interface)

Containerization: Docker & Docker Compose

## Images

### Flights
<img width="1822" height="1138" alt="image" src="https://github.com/user-attachments/assets/5a83ae83-33e5-4d25-9620-fc794432849b" />

### Kafka UI
<img width="1822" height="1138" alt="image" src="https://github.com/user-attachments/assets/40fe9bcd-f374-44e2-ac2e-60d3c75cf9aa" />


