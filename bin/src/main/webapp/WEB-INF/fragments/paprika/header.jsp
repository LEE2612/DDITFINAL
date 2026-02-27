<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<header class="global-header">
    <div class="header-center-group">
        <a href="/" class="logo"> 
            <i class="fas fa-globe" style="font-size: 25px; margin-right: 5px; margin-top: 2px"></i>
            G-TCS
        </a>
    </div>

    <jsp:include page="/WEB-INF/views/component/ticker.jsp" />

    <div class="header-right-area">
        
        <%-- 1. 로그인 된 상태 (초기에는 숨김) --%>
        <div id="header-auth-user" class="user-menu-wrapper" style="display: none;">
            <span class="header-user-name" style="font-size: 15px; margin-top: 1px;">
                <span id="headerUserName"></span>님 </span>
            
            <div class="user-menu-container">
                <a href="javascript:void(0);" class="menu-trigger" onclick="toggleUserMenu()">
                    <i class="fa-solid fa-bars"></i>
                </a>
                
                <div id="userDropdown" class="dropdown-content">
                    <div class="dropdown-info">
                        <span class="info-name">
                            <span id="dropdownUserName"></span>님 </span>
                        <span class="info-status">Logged in</span>
                    </div>
                    
                    <div class="dropdown-divider"></div>
                    
                    <a href="/client/member/memberdetail/detail" class="dropdown-item">
                        <i class="fa-solid fa-circle-user"></i> 회원 상세 정보
                    </a>
                    
                    <a href="javascript:void(0);" class="dropdown-item logout-item" onclick="jwtLogout()">
                        <i class="fa-solid fa-right-from-bracket"></i> 로그아웃
                    </a>
                </div>
            </div>
        </div>

        <%-- 2. 로그인이 안 된 상태 (Guest) (초기에는 숨김) --%>
        <div id="header-auth-guest" class="guest-menu" style="display: none;">
            <a href="/member/auth/session/login" class="header-link login-btn">
                <i class="fa-solid fa-arrow-right-to-bracket"></i>
                <span>로그인</span>
            </a>
            <div class="v-divider-small"></div>
            <a href="/member/auth/signup/form" class="header-link signup-btn">
                <i class="fa-solid fa-user-plus"></i>
                <span>회원가입</span>
            </a>
        </div>
        
    </div>
</header>

<script>
(function() {
    // 1. JWT 파싱 함수
    function parseJwt(token) {
        try {
            const base64Url = token.split('.')[1];
            const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
            const jsonPayload = decodeURIComponent(atob(base64).split('').map(function(c) {
                return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
            }).join(''));
            return JSON.parse(jsonPayload);
        } catch (e) {
            console.error("Token parsing failed", e);
            return null;
        }
    }

    // 2. 헤더 UI 업데이트 로직
    function updateHeaderUI() {
        const token = localStorage.getItem('accessToken');
        const userDiv = document.getElementById('header-auth-user');
        const guestDiv = document.getElementById('header-auth-guest');
        
        // window.USER_CONTEXT 초기화
        window.USER_CONTEXT = { memId: 0, memRole: 'GUEST', memName: '' };

        if (token) {
            const payload = parseJwt(token);
            if (payload && payload.realUser) {
                // 전역 변수 설정
                window.USER_CONTEXT = {
                    memId: payload.realUser.memId,
                    memRole: payload.realUser.memRole,
                    memName: payload.realUser.memName
                };

                // 이름 주입
                const nameText = payload.realUser.memName;
                document.getElementById('headerUserName').textContent = nameText;
                document.getElementById('dropdownUserName').textContent = nameText;

                // UI 전환
                if(userDiv) userDiv.style.display = 'flex';
                if(guestDiv) guestDiv.style.display = 'none';
                
                // Axios 헤더 설정 (필요시)
                if(window.axios) {
                    window.axios.defaults.headers.common['Authorization'] = 'Bearer ' + token;
                }
                
                console.log("🌐 Logged In:", window.USER_CONTEXT);
                return;
            }
        }

        // 토큰이 없거나 유효하지 않으면 게스트 메뉴 표시
        if(userDiv) userDiv.style.display = 'none';
        if(guestDiv) guestDiv.style.display = 'flex';
        console.log("🌐 Guest Mode");
    }

    // 3. 페이지 로드 시 실행
    document.addEventListener('DOMContentLoaded', updateHeaderUI);
})();

// ===================== 전역 함수 (외부 호출용) =====================

// 드롭다운 토글
function toggleUserMenu() {
    const dropdown = document.getElementById("userDropdown");
    if (dropdown) {
        dropdown.classList.toggle("show");
    }
}

// 메뉴 외부 클릭 시 닫기
window.addEventListener('click', function(event) {
    if (!event.target.matches('.menu-trigger') && !event.target.matches('.fa-bars')) {
        const dropdowns = document.getElementsByClassName("dropdown-content");
        for (let i = 0; i < dropdowns.length; i++) {
            const openDropdown = dropdowns[i];
            if (openDropdown.classList.contains('show')) {
                openDropdown.classList.remove('show');
            }
        }
    }
});

// 로그아웃 (JWT 방식)
function jwtLogout() {
    if (confirm("로그아웃 하시겠습니까?")) {
        localStorage.removeItem('accessToken'); // 토큰 삭제
        // 필요시 리프레시 토큰 삭제 로직 추가
        // localStorage.removeItem('refreshToken'); 
        
        alert("로그아웃 되었습니다.");
        window.location.href = "/"; // 메인으로 이동
    }
}
</script>