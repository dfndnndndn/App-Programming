#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

// 인접 행렬로 파이프 타입 저장 (0: 연결 없음, 1: A, 2: B, 3: C)
int adj[101][101];
int max_infected = 0;
int N, K;

// step: 현재 행동 횟수, last_type: 직전에 연 파이프 종류, visited: 감염 여부 배열
void dfs(int step, int last_type, bool visited[]) {
    // 현재 감염된 노드 수 카운트 및 최댓값 갱신
    int current_count = 0;
    for (int i = 1; i <= N; i++) {
        if (visited[i]) current_count++;
    }
    if (current_count > max_infected) {
        max_infected = current_count;
    }

    // k번 모두 사용했거나 모든 배양체가 감염되었다면 종료
    if (step == K || max_infected == N) {
        return;
    }

    // 1(A), 2(B), 3(C) 파이프 중 하나를 선택
    for (int type = 1; type <= 3; type++) {
        // 직전과 같은 파이프를 연속으로 여는 것은 의미가 없으므로 스킵
        if (type == last_type) continue;

        // 다음 상태를 위한 visited 배열 복사
        bool next_visited[101];
        memcpy(next_visited, visited, sizeof(bool) * (N + 1));

        // BFS를 통해 현재 감염된 노드에서 'type' 파이프로 연결된 모든 노드 감염시키기
        int queue[101];
        int front = 0, rear = 0;

        for (int i = 1; i <= N; i++) {
            if (next_visited[i]) {
                queue[rear++] = i;
            }
        }

        bool changed = false; // 이번 턴에 새로 감염된 노드가 있는지 확인
        while (front < rear) {
            int curr = queue[front++];

            for (int next = 1; next <= N; next++) {
                if (!next_visited[next] && adj[curr][next] == type) {
                    next_visited[next] = true;
                    queue[rear++] = next;
                    changed = true;
                }
            }
        }

        // 새로 감염된 노드가 있을 때만 다음 단계로 진행 (가지치기)
        if (changed) {
            dfs(step + 1, type, next_visited);
        }
    }
}

int solution(int n, int infection, int** edges, size_t edges_rows, size_t edges_cols, int k) {
    N = n;
    K = k;
    max_infected = 1;

    // 전역 변수 초기화 (여러 테스트 케이스 실행 대비)
    memset(adj, 0, sizeof(adj));

    // 트리 간선 정보 저장
    for (size_t i = 0; i < edges_rows; i++) {
        int u = edges[i][0];
        int v = edges[i][1];
        int type = edges[i][2];
        adj[u][v] = type;
        adj[v][u] = type;
    }

    // 초기 감염 상태 설정
    bool visited[101] = {false};
    visited[infection] = true;

    // 백트래킹 시작
    dfs(0, 0, visited);

    return max_infected;
}