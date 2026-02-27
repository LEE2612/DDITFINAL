package kr.or.gtcs.util;

import java.util.UUID;


import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
public class EmailCheck {
	
	private final JavaMailSender mailSender;
	
	public EmailCheck(JavaMailSender mailSender) {
		this.mailSender = mailSender;
	}

	/**
	 * @param to 받는사람
	 * @param subject 메일 제목
	 * @param text 메일 내용
	 */
	public void emailCheck(String to, String subject, String text) {
		
		SimpleMailMessage message = new SimpleMailMessage();
		message.setTo(to);              // 받는 사람
        message.setSubject(subject);     // 제목
        message.setText(text);           // 내용
        message.setFrom("wonhyo.970204@gmail.com"); // 보내는 사람 (설정과 일치해야 함)
        mailSender.send(message);
	}
	
	/** 
	 * 이메일 인증코드 6자리
	 */
	public String sendEmailCode(String to) {
		UUID ui = UUID.randomUUID() ; 
		String randomNumber = ui.toString().replace("-", ""); 
		String code = randomNumber.substring(0, 6);
		String subject = "G-TCS 이메일 인증코드입니다.";
		String text = "회원가입 인증번호 : [" + code + "]";
		emailCheck(to, subject, text); 
		return code;
	}
}
