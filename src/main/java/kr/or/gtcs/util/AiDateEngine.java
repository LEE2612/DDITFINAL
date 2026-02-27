package kr.or.gtcs.util;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.stereotype.Component;

import lombok.RequiredArgsConstructor;

@Component
@RequiredArgsConstructor
public class AiDateEngine {
	
	private final ChatClient chatClient;
	
//	public String hsCondeCreate(String message) {	
//		return chatClient.prompt()
//                .system("너는 관세업무 전문가야 hs코드를 뽑아줘")
//                .user(message)
//                .call()
//                .content();
//	}
	
	public <T> String aiDocAnalyzer(T dto) {
		
	    String className = dto.getClass().getSimpleName().equals("ExportMasterDTO") ? "수출신고서" : "수입신고서";
	    
		String systemPrompt = "당신은 전문 관세사입니다."+ className +" 데이터의 적합성과 위험도를 산정하세요. "
	            + "결과는 반드시 아래의 JSON 형식으로만 답변하고, 다른 설명은 절대 생략하세요. "
	            + "{"
	            + "  \"docScore\": 적합성 점수(0-100), "
	            + "  \"docComment\": \"서류 적합성 전체 분석 의견\", "
	            + "  \"riskScore\": 위험도 점수(0-100, 높을수록 위험), "
	            + "  \"riskComment\": \"위험도가 산정된 구체적인 법적/물류적 근거\" "
	            + "}";
		
		String content = chatClient.prompt()
                .system(systemPrompt)
                .user("분석할 수입 신고 데이터 :" + dto.toString())
                .call()
                .content();
		
		if (content.contains("```json")) {
	        content = content.substring(content.indexOf("```json") + 7);
	        content = content.substring(0, content.lastIndexOf("```"));
	    } else if (content.contains("```")) {
	        content = content.substring(content.indexOf("```") + 3);
	        content = content.substring(0, content.lastIndexOf("```"));
	    }
		
		return content.trim();
	}
}
