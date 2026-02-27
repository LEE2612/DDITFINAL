package kr.or.gtcs.scheduler;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import kr.or.gtcs.importmaster.mapper.ImportMasterMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Component
@RequiredArgsConstructor
public class DelayCheckScheduler {

    private final ImportMasterMapper impMapper;

    /**
     * 매일 자정(00:00:00)에 실행되는 3일 지연 체크 스케줄러
     * 배정일로부터 3일이 경과했는데도 처리가 안 된 건을 DELAY_YN = 'Y'로 변경
     */
    @Scheduled(cron = "0 0 0 * * *")
    //@Scheduled(fixedDelay = 5000)
    @Transactional(rollbackFor = Exception.class)
    public void updateDelayedImports() {
        log.info("========== [스케줄러 시작] 수입신고 3일 지연 검사 ==========");
        
        try {
            int delayedCount = impMapper.updateDelayedYn();
            log.info("처리 지연(3일 경과)으로 상태가 변경된 문서 수: {}건", delayedCount);
        } catch (Exception e) {
            log.error("지연 상태 업데이트 중 오류 발생", e);
        }
        
        log.info("========== [스케줄러 종료] 수입신고 3일 지연 검사 ==========");
    }
}