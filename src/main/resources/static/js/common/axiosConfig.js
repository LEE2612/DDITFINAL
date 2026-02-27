/**
 * 
 */

 axios.interceptors.request.use(
    function (config) {
        // 로컬 스토리지에서 저장된 토큰을 꺼냅니다.
        const token = localStorage.getItem("accessToken");

        // 토큰이 존재한다면 헤더에 Authorization 항목을 추가합니다.
        if (token) {
            // Bearer 뒤에 한 칸 띄우는 것이 표준 규격입니다.
            config.headers['Authorization'] = 'Bearer ' + token;
        }

        return config;
    },
    function (error) {
        // 요청 에러 직전 호출됩니다.
        return Promise.reject(error);
    }
);

axios.interceptors.response.use(
    function (response) {
        // 200번대 응답은 그대로 전달합니다.
        return response;
    },
    function (error) {
        // 401(미인증) 또는 403(권한없음) 에러가 오면 세션 만료 처리를 합니다.
        if (error.response && (error.response.status === 401 || error.response.status === 403)) {
            alert("인증이 만료되었거나 권한이 없습니다. 다시 로그인해주세요.");
            
            // 저장된 토큰을 지우고 로그인 페이지로 보냅니다.
            localStorage.removeItem("accessToken");
            window.location.href = "/member/auth/session/login"; 
        }
        return Promise.reject(error);
    }
);