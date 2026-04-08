# Dashboard Query Notes — v0.1

> 목적: 기본 대시보드의 핵심 쿼리 의미를 간단히 설명한다.
> Single source of truth: docs/observability-standard.md
> 최종 수정: 2026-02-20

---

## 1. Infra Overview
- CPU Usage (%)
  - Query: `100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)`
  - 의미: idle 시간을 제외한 CPU 사용률 평균
- Memory Usage (%)
  - Query: `100 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100)`
  - 의미: 사용 가능한 메모리를 제외한 사용률
- Disk Usage (%)
  - Query: `100 - (node_filesystem_avail_bytes{fstype!~"tmpfs|overlay"} / node_filesystem_size_bytes{fstype!~"tmpfs|overlay"} * 100)`
  - 의미: tmpfs/overlay 제외한 디스크 사용률
- Network RX/TX
  - Query: `rate(node_network_receive_bytes_total[5m])`, `rate(node_network_transmit_bytes_total[5m])`
  - 의미: 네트워크 수신/송신 바이트 처리량

## 2. Containers Overview
- Container CPU (Top 10)
  - Query: `topk(10, rate(container_cpu_usage_seconds_total[5m]))`
  - 의미: CPU 사용량 상위 10개 컨테이너
- Container Memory (Top 10)
  - Query: `topk(10, container_memory_usage_bytes)`
  - 의미: 메모리 사용량 상위 10개 컨테이너
- Container Network RX/TX
  - Query: `sum by (name) (rate(container_network_receive_bytes_total[5m]))`, `sum by (name) (rate(container_network_transmit_bytes_total[5m]))`
  - 의미: 컨테이너별 네트워크 수신/송신 처리량

## 3. MySQL Overview
- Threads Connected
  - Query: `mysql_global_status_threads_connected`
  - 의미: 현재 연결된 세션 수
- Queries Per Second
  - Query: `rate(mysql_global_status_queries[5m])`
  - 의미: 초당 쿼리 처리량
- Slow Queries (rate)
  - Query: `rate(mysql_global_status_slow_queries[5m])`
  - 의미: 슬로우 쿼리 발생률
- InnoDB Buffer Pool Usage (%)
  - Query: `100 * (mysql_global_status_innodb_buffer_pool_pages_data / mysql_global_status_innodb_buffer_pool_pages_total)`
  - 의미: 버퍼풀 사용 비율

## 4. OTel Collector Overview
- Accepted Metric Points (rate)
  - Query: `sum by (receiver) (rate(otelcol_receiver_accepted_metric_points[5m]))`
  - 의미: 수신한 메트릭 포인트 처리량
- Refused Metric Points (rate)
  - Query: `sum by (receiver) (rate(otelcol_receiver_refused_metric_points[5m]))`
  - 의미: 수신 거부된 메트릭 포인트 처리량
- Exported Metric Points (rate)
  - Query: `sum by (exporter) (rate(otelcol_exporter_sent_metric_points[5m]))`
  - 의미: exporter로 전송된 메트릭 포인트 처리량
- Exporter Send Failures (rate)
  - Query: `sum by (exporter) (rate(otelcol_exporter_send_failed_metric_points[5m]))`
  - 의미: exporter 전송 실패율
- Collector CPU/Memory
  - Query: `rate(process_cpu_seconds_total{job="otel-collector"}[5m])`, `process_resident_memory_bytes{job="otel-collector"}`
  - 의미: Collector 자체 리소스 사용량

## 5. SLI Panels (Step 8)
- Error Rate (5m)
  - Query: `sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) / sum(rate(http_server_requests_seconds_count[5m])) * 100`
  - 의미: 전체 요청 대비 5xx 비율(%)
- P95 Latency
  - Query: `histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket[5m])))`
  - 의미: 최근 5분 기준 p95 응답 시간
- Availability (30d)
  - Query: `(1 - (sum(increase(http_server_requests_seconds_count{status=~"5.."}[30d])) / sum(increase(http_server_requests_seconds_count[30d])))) * 100`
  - 의미: 30일 기준 가용성 추정치(%)

## 6. Drilldown Links (Metrics → Logs → Traces)
- Recommended placement:
  - dashboard detail panel
  - incident review or weekly review page
- Grafana Explore 데이터소스:
  - Metrics: Prometheus
  - Logs: Loki
  - Traces: Tempo
- 참고:
  - keep drilldown links generated from datasource UID, query, and selected time range
