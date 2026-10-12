#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>

#define INF 999999

// info_rows는 2차원 배열 info의 행 길이, info_cols는 2차원 배열 info의 열 길이입니다.
int solution(int** info, size_t info_rows, size_t info_cols, int n, int m) {
    // dp[i] : A가 i개의 흔적을 남겼을 때, B가 남기는 흔적의 최솟값
    int* dp = (int*)malloc(sizeof(int) * n);
    int* next_dp = (int*)malloc(sizeof(int) * n);
    
    // 초기화
    for (int i = 0; i < n; i++) {
        dp[i] = INF;
    }
    dp[0] = 0;
    
    for (size_t k = 0; k < info_rows; k++) {
        int a_trace = info[k][0];
        int b_trace = info[k][1];
        
        // next_dp 초기화
        for (int i = 0; i < n; i++) {
            next_dp[i] = INF;
        }
        
        for (int i = 0; i < n; i++) {
            if (dp[i] == INF) {
                continue;
            }
            
            // 1. A도둑이 훔치는 경우
            if (i + a_trace < n) {
                if (next_dp[i + a_trace] > dp[i]) {
                    next_dp[i + a_trace] = dp[i];
                }
            }
            
            // 2. B도둑이 훔치는 경우
            if (dp[i] + b_trace < m) {
                if (next_dp[i] > dp[i] + b_trace) {
                    next_dp[i] = dp[i] + b_trace;
                }
            }
        }
        
        // 모든 상태 갱신 후 dp 배열 덮어쓰기
        for (int i = 0; i < n; i++) {
            dp[i] = next_dp[i];
        }
    }
    
    int answer = -1;
    // A도둑의 흔적이 가장 적은 경우부터 탐색
    for (int i = 0; i < n; i++) {
        if (dp[i] < m) {
            answer = i;
            break;
        }
    }
    
    // 동적 할당 메모리 해제
    free(dp);
    free(next_dp);
    
    return answer;
}