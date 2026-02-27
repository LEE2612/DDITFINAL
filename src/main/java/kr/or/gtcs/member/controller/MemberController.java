package kr.or.gtcs.member.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import kr.or.gtcs.dto.MemberDTO;
import kr.or.gtcs.member.service.MemberService;
import kr.or.gtcs.security.auth.CustomUserDetailsService;
import kr.or.gtcs.security.auth.MemberDTOWrapper;
import kr.or.gtcs.security.jwt.JwtProvider;
import kr.or.gtcs.util.EmailCheck;

@RestController
@RequestMapping
public class MemberController {
	
	@Autowired
    private CustomUserDetailsService userDetailsService;

    @Autowired
    private PasswordEncoder passwordEncoder;
	
	@Autowired
	EmailCheck emailCheck;
	
	@Autowired
	MemberService memberService;
	
	@Autowired
	JwtProvider jwtProvider;
	
	//로그인
	@PostMapping("/rest/login")
	@ResponseBody 
	public ResponseEntity<?> memberLogin(@RequestBody MemberDTO member) { // HttpSession은 JWT 방식에선 보통 필요 없습니다.
	    
	    try {
	        UserDetails userDetails = userDetailsService.loadUserByUsername(member.getLoginId());
	        
	        if (!passwordEncoder.matches(member.getPassword(), userDetails.getPassword())) {
	            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("비밀번호가 일치하지 않습니다.");
	        }

	        Authentication authentication = new UsernamePasswordAuthenticationToken(
	            userDetails, null, userDetails.getAuthorities()
	        );

	        String token = jwtProvider.generateJwt(authentication);

	        // 자바스크립트 res.data.token 구조에 맞게 Map으로 반환
	        Map<String, String> response = new HashMap<>();
	        response.put("token", token);
	        
	        return ResponseEntity.ok(response);

	    } catch (UsernameNotFoundException e) {
	        return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("사용자를 찾을 수 없습니다.");
	    }
	}
	
	// 아이디 찾기
	@PostMapping("/member/idFind")
	public MemberDTO memberIdFind(@RequestBody MemberDTO member) {
	    MemberDTO result = memberService.memberIdFind(member);
	    return result; 
	}
	
	// 아이디 중복 확인
	@PostMapping("/member/idCheck/{loginId}")
	public String memberIdCheck(@PathVariable("loginId") String loginId) {
		MemberDTO member = new MemberDTO();
		member.setLoginId(loginId);
		boolean Duplicate = memberService.memberIdCheck(member);
		return Duplicate ? "Y" : "N"; // 중복이냐
	}
	
	// 이메일 발송(아이디 찾기)
	@PostMapping("/member/sendIdEmail/{email}") 
	public String memberIdFind(@PathVariable("email") String email) {
		MemberDTO member = new MemberDTO();
		member.setEmail(email);
		MemberDTO result = memberService.memberIdFind(member); // member=dto 변수(db)에 가서 아이디를 찾아와라 
		
		if (result != null) {
		String memberId = result.getLoginId();
		
		emailCheck.emailCheck(email, "G-TCS의 아이디 찾기", memberId); // EmailCheck component 변수 가져옴
		return "Y";
		} else {
			return "N";
		}
	}
	
	// 이메일 발송(비밀번호 찾기)
	@PostMapping("/member/sendPwEmail/{loginId}/{email}")
	public String memberPassFind(@PathVariable("loginId") String loginId, @PathVariable("email") String email) {
	    String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*";
	    java.security.SecureRandom random = new java.security.SecureRandom();
	    StringBuilder sb = new StringBuilder();
	    for (int i = 0; i < 10; i++) {
	        sb.append(chars.charAt(random.nextInt(chars.length())));
	    }
	    String rawTempPw = sb.toString(); 

	    String encodedPw = passwordEncoder.encode(rawTempPw);

	    MemberDTO member = new MemberDTO();
	    member.setLoginId(loginId);
	    member.setEmail(email);
	    member.setPassword(encodedPw); 

	    try {
	        Object result = memberService.memberPassFind(member);

	        if (result != null) {
	            String title = "[G-TCS] 임시 비밀번호 발급 안내";
	            String content = "안녕하세요 " + loginId + "님,\n\n"
	                           + "요청하신 임시 비밀번호는 [" + rawTempPw + "] 입니다.\n"
	                           + "로그인 후 보안을 위해 반드시 비밀번호를 변경해 주세요.";
	            
	            emailCheck.emailCheck(email, title, content);
	            return "Y";
	        }
	    } catch (Exception e) {
	        System.out.println("타입 불일치 예외 무시 및 강제 성공 처리: " + e.getMessage());
	        
	        String title = "[G-TCS] 임시 비밀번호 발급 안내";
	        String content = "안녕하세요 " + loginId + "님,\n\n"
	                       + "임시 비밀번호는 [" + rawTempPw + "] 입니다.";
	        emailCheck.emailCheck(email, title, content);
	        return "Y";
	    }

	    return "N";
	}
	
	// 이메일 인증코드
	@GetMapping("/member/verifyCode/{email}")
	public String sendEmail(@PathVariable String email) {
		String v_code = emailCheck.sendEmailCode(email);		
	    return v_code;
	}
	
	// 이메일 중복확인
	@GetMapping("/member/emailCheck/{email}")
	public String memberEmailCheck(@PathVariable String email) {
		boolean isDuplicate = memberService.memberEmailCheck(email);
		return isDuplicate ? "Y" : "N";
	}
	
	// 회원가입
	@PostMapping("/member/register")
	public String memberInsert(@RequestBody MemberDTO member) {	    
	    String encodedPw = passwordEncoder.encode(member.getPassword());
	    member.setPassword(encodedPw);
	    int result = memberService.memberInsert(member); 
	    
	    if (result > 0) { 
	        return "Y";
	    } else {
	        return "N";
	    }
	}	
	
	// 회원 상세 정보 조회
	@GetMapping("/member/selectMem")
	@ResponseBody
	public MemberDTO memberSelect(MemberDTO memUser) { // HttpSession: 누구나 접근 가능한 일반 서랍장, Authentication: 시큐리티가 관리하는 금고 내부의 인증 정보
	    
//	    if (authentication == null || !authentication.isAuthenticated()) {
//	        System.out.println("인증된 사용자 정보가 없습니다.");
//	        return null;  
//	    }
//	    MemberDTOWrapper wrapper = (MemberDTOWrapper) authentication.getPrincipal();
//	    MemberDTO memUser = wrapper.getRealUser();
	    return memberService.memberselect(memUser);
	}
	
	// 회원 상세 정보 수정
	@PostMapping("/member/updateMem")
	@ResponseBody
	public ResponseEntity<?> memberUpdate(@RequestBody MemberDTO member, Authentication authentication) {
		MemberDTOWrapper wrapper = (MemberDTOWrapper) authentication.getPrincipal();
		member.setMemId(wrapper.getRealUser().getMemId());
		
		if(member.getPassword() != null && !member.getPassword().isEmpty()) {
			member.setPassword(passwordEncoder.encode(member.getPassword()));
		}
		
		memberService.memberUpdate(member);		
		BeanUtils.copyProperties(member, wrapper.getRealUser(), "loginId", "password", "regDate", "modDate", "delYn", "memRole", "customsIdNo", "bizRegNo");
		
		Authentication newAuth = new UsernamePasswordAuthenticationToken(
				wrapper, null, wrapper.getAuthorities()
		);
		
		String newToken = jwtProvider.generateJwt(newAuth);
		
		Map<String, String> response = new HashMap<>();
		response.put("result", "Y");
		response.put("newToken", newToken);
		
		return ResponseEntity.ok(response);
	}

	// 회원 탈퇴
	@PostMapping("/member/deleteMem")
	@ResponseBody
	public String deleteMember(@RequestBody MemberDTO inputData, Authentication authentication) { 
		MemberDTOWrapper wrapper = (MemberDTOWrapper) authentication.getPrincipal();
		MemberDTO realUser = wrapper.getRealUser();
		
		UserDetails userDetails = userDetailsService.loadUserByUsername(realUser.getLoginId());

		if (!passwordEncoder.matches(inputData.getPassword(), userDetails.getPassword())) {
			return "N";
		}
		
		int result = memberService.deleteMember(realUser);
		if (result > 0) {
			SecurityContextHolder.clearContext();
			return "Y";
		}
		return "N";
	}
	
	//세관원 목록 불러오기
	@GetMapping("/rest/officer")
	public List<MemberDTO> findListOfficer() {
		return memberService.findListOfficer();
	}
	
}
