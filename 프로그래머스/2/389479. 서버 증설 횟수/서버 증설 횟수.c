#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>

// players_len은 배열 players의 길이입니다.
int solution(int players[], size_t players_len, int m, int k) {
    int answer = 0;
    int added[24] = {0}; //각 시간대별 새로 증설된 서버 수를 저장

    for (size_t i = 0; i < players_len; i++) {
        // 현재 시각 i에 가동 중인 증설 서버 수 계산
        int current_running = 0;
        int start = (i >= (size_t)k) ? (int)i - k + 1 : 0;
        
        for (int j = start; j < (int)i; j++) {
            current_running += added[j];
        }

        // 현재 시간대에 필요한 서버 수
        int required = players[i] / m;

        // 부족한 수만큼 서버 증설
        if (current_running < required) {
            int needed = required - current_running;
            added[i] = needed;
            answer += needed;
        }
    }

    return answer;
}