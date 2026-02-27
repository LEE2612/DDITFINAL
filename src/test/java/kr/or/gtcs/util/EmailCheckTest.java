package kr.or.gtcs.util;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import lombok.extern.slf4j.Slf4j;

@Slf4j
@SpringBootTest
class EmailCheckTest {
	
	@Autowired
	EmailCheck emailCheck;
	
	@Test
	void test() {
		emailCheck.emailCheck("suminiu20@naver.com","숨 비밀번호 해킹함","중고나라 사기칠거임");
	}
	
	@Test
	@DisplayName("security 암호화")
	void suminEnc() {
		String suminPassd="12345";
		// 암호화시켜서 못 알아보게
		
		PasswordEncoder passEncoder = new BCryptPasswordEncoder();
        String encCode =   passEncoder.encode(suminPassd);  // db 사용자 테이블 암호 컬럼에 이 값을 저장
        boolean sameChk  = passEncoder.matches("5234", encCode); // 사용자 입력과 비교할 때
        
        log.info("암호화된 값 {}",encCode);
        
        assertEquals(true, sameChk);
        
        
	}
	
}
