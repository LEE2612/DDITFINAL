<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8" />

<meta name="viewport" content="width=device-width, initial-scale=1.0" />

<title>G-TCS 관세행정 통합포털</title>

<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />

<!-- axios 라이브러리 추가 -->
<script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>

<style>

/* ========== 기본 설정 ========== */
* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
}

html {
	scroll-behavior: smooth;
	scroll-snap-type: y mandatory;
}

body {
	font-family: "Malgun Gothic", -apple-system, BlinkMacSystemFont,
		sans-serif;
	background: #f5f5f5;
	min-height: 100vh;
	position: relative;
	overflow-x: hidden;
}

/* ========== 스크롤 인디케이터 ========== */
.scroll-indicator {
	position: fixed;
	right: 30px;
	top: 50%;
	transform: translateY(-50%);
	z-index: 999;
	display: flex;
	flex-direction: column;
	gap: 25px;
}

.scroll-dot {
	width: 16px;
	height: 16px;
	border-radius: 50%;
	background: rgba(255, 255, 255, 0.3);
	cursor: pointer;
	transition: all 0.3s ease;
	position: relative;
	border: 2px solid rgba(255, 255, 255, 0.5);
}

.scroll-dot:hover {
	background: rgba(255, 255, 255, 0.6);
	transform: scale(1.2);
	border-color: white;
}

.scroll-dot.active {
	background: transparent;
	border: none;
	width: 32px;
	height: 32px;
	border-radius: 0;
	display: flex;
	align-items: center;
	justify-content: center;
	font-size: 26px;
	transition: all 0.3s ease;
}

.scroll-dot.active::before {
	content: '🚢';
	opacity: 0;
	animation: fadeIn 0.3s ease forwards;
}

@keyframes fadeIn {
to  {
    opacity:1;
}
}

.scroll-dot::after {
	content: attr(data-label);
	position: absolute;
	right: 30px;
	top: 50%;
	transform: translateY(-50%);
	white-space: nowrap;
	font-size: 13px;
	font-weight: 600;
	color: white;
	opacity: 0;
	transition: opacity 0.3s ease;
	pointer-events: none;
	background: rgba(0, 0, 0, 0.7);
	padding: 6px 12px;
	border-radius: 6px;
}

.scroll-dot:hover::after {
	opacity: 1;
}

.scroll-dot.active::after {
	opacity: 0;
}

/* ========== 페이지 섹션 스냅 설정 ========== */
.snap-section {
	scroll-snap-align: start;
	scroll-snap-stop: always;
	min-height: 100vh;
	position: relative;
}

/* ========== 헤더 스타일 ========== */
.global-header {
	background: white;
	color: #333;
	padding: 0;
	box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
	position: sticky;
	top: 0;
	z-index: 1000;
	display: flex;
	align-items: center;
	min-height: 70px;
}

.header-center-group {
	padding: 0 30px;
	display: flex;
	align-items: center;
}

.logo {
	font-size: 24px;
	font-weight: 700;
	color: #0f4c81;
	text-decoration: none;
	display: flex;
	align-items: center;
	transition: all 0.3s ease;
}

.logo i {
	font-size: 18px;
	margin-right: 10px;
}

.header-right-area {
	display: flex;
	align-items: center;
	gap: 15px;
	padding: 0 20px;
	margin-left: auto;
}

.user-info-text {
	color: #333;
	font-size: 14px;
}

.user-name {
	font-weight: 600;
	color: #0f4c81;
}

.logout-icon-btn {
	color: #666;
	font-size: 20px;
	transition: all 0.3s ease;
	text-decoration: none;
}

.logout-icon-btn:hover {
	color: #e74c3c;
	transform: scale(1.15);
}

/* ========== 첫 번째 페이지: 별 배경 + 아이콘 바 ========== */
.first-page {
	background: linear-gradient(180deg, #1a2332 0%, #2d4a6e 50%, #4a7ba8 100%);
	min-height: 100vh;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	align-items: center;
	position: relative;
	overflow: hidden;
}

.stars {
	position: absolute;
	width: 100%;
	height: 100%;
	top: 0;
	left: 0;
	pointer-events: none;
}

.star {
	position: absolute;
	width: 2px;
	height: 2px;
	background: white;
	border-radius: 50%;
	animation: twinkle 3s infinite ease-in-out;
}

@keyframes twinkle { 
0%, 100% {
	opacity: 0.3;
}
50% {
   opacity:1;
}
}

.hero-section {
	flex: 1;
	display: flex;
	flex-direction: column;
	justify-content: center;
	align-items: center;
	text-align: center;
	padding: 60px 40px;
}

.hero-title {
	font-size: 58px;
	color: white;
	font-weight: 900;
	line-height: 1.3;
	text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.bottom-icon-bar {
	width: 60.8%;
	max-width: 1400px;
	background: white;
	border-radius: 20px;
	margin-bottom: 40px;
	padding: 30px 40px;
	box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
	position: relative;
	z-index: 2;
}

.icon-scroll-wrapper {
	display: flex;
	align-items: center;
	gap: 20px;
}

.icon-scroll-container {
	flex: 1;
	overflow-x: auto;
	scrollbar-width: none;
}

.icon-scroll-container::-webkit-scrollbar {
	display: none;
}

.icons-horizontal {
	display: flex;
	gap: 15px;
	min-width: min-content;
}

.icon-box {
	display: flex;
	flex-direction: column;
	align-items: center;
	text-decoration: none;
	padding: 20px 25px;
	background: #f8f9fa;
	border-radius: 15px;
	transition: all 0.3s ease;
	border: 2px solid #e0e0e0;
	min-width: 120px;
}

.icon-box:hover {
	background: #0f4c81;
	border-color: #0f4c81;
}

.icon-box-icon {
	width: 60px;
	height: 60px;
	display: flex;
	align-items: center;
	justify-content: center;
	font-size: 30px;
	color: #0f4c81;
	margin-bottom: 10px;
}

.icon-box:hover .icon-box-icon, .icon-box:hover .icon-box-text {
	color: white;
}

.icon-box-text {
	font-size: 13px;
	font-weight: 600;
	color: #333;
}

/* ========== 두 번째 페이지: 레이아웃 및 비대칭 테두리 수정 ========== */
.second-page {
	background: linear-gradient(135deg, #f0f4f8 0%, #e1e8f0 100%);
	min-height: 100vh;
	display: flex;
	align-items: center;
	justify-content: center;
	position: relative;
}

.second-page-logo {
    position: absolute;
    top: 80px;
    left: 50%;
    transform: translateX(-50%);
    font-size: 36px;
    font-weight: 700;
    color: #0f4c81;
    z-index: 10;
    display: flex;
    align-items: center;
    gap: 12px;
}

/* 레이아웃 크기 축소 및 그리드 설정 */
.kwater-layout {
	max-width: 1300px;
	width: 95%;
	margin: 0 auto;
	display: grid;
	grid-template-columns: 400px 1fr 400px;
	grid-template-rows: 220px 220px;
	gap: 25px;
	height: auto;
	padding: 100px 0 40px 0;
}
/* 공통 카드 스타일 및 우선순위 강화 */
.kwater-layout .ceo-card, .kwater-layout .strategy-card, .kwater-layout .location-card,
	.kwater-layout .sns-card {
	padding: 20px;
	box-shadow: 0 8px 30px rgba(0, 0, 0, 0.15);
	display: flex;
	flex-direction: column;
}

/* 1. 공지사항: 왼쪽 위/오른쪽 아래 둥글게 */
.kwater-layout .ceo-card {
	grid-column: 1;
	grid-row: 1;
	background: linear-gradient(135deg, #1a2845 0%, #2c3e5f 100%);
	color: white;
	border-radius: 40px 0 40px 0;
}

/* 2. 행정예고: 왼쪽 위/오른쪽 아래 둥글게 */
.kwater-layout .strategy-card {
	grid-column: 1;
	grid-row: 2;
	background: linear-gradient(135deg, #b8d9f5 0%, #9ac8f0 100%);
	border-radius: 40px 0 40px 0;
}

/* 3. 신속한 통관 물류 지원 (중앙 슬라이더): 위쪽 양옆 둥글게 */
.kwater-layout .main-slider {
	grid-column: 2;
	grid-row: 1/3;
	background: linear-gradient(135deg, #1a2845 0%, #2c5282 100%);
	border-radius: 40px 40px 0 0;
	overflow: hidden;
	position: relative;
	box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
}

/* 4. 민원사항: 왼쪽 위/오른쪽 아래 둥글게 */
.kwater-layout .location-card {
	grid-column: 3;
	grid-row: 1;
	background: white;
	border-radius: 40px 0 40px 0;
}

/* 5. 통관절차 안내: 왼쪽 위/오른쪽 아래 둥글게 */
.kwater-layout .sns-card {
	grid-column: 3;
	grid-row: 2;
	background: linear-gradient(135deg, #d4e7f7 0%, #c0ddf5 100%);
	border-radius: 40px 0 40px 0;
}

/* 카드 내부 텍스트 스타일링 */
.kwater-layout h3 {
	font-size: 16px;
	margin-bottom: 12px;
	font-weight: 700;
}

.kwater-layout ul {
	list-style: none;
	flex: 1;
}

.kwater-layout li {
	padding: 5px 0;
	border-bottom: 1px solid rgba(0, 0, 0, 0.05);
	font-size: 11px;
	display: flex;
	justify-content: space-between;
}

.ceo-card li {
	border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.kwater-layout li span {
    font-size: 14px;    
}

.kwater-layout .date {
	opacity: 0.7;
	font-size: 15px;
}

.main-slider .slide {
	display: none;
	padding: 40px;
	min-height: 100%;
	align-items: center;
	justify-content: center;
	text-align: center;
}

.main-slider .slide.active {
	display: flex;
	flex-direction: column;
}

.slide-content h2 {
	font-size: 32px;
	color: white;
	margin-bottom: 20px;
	font-weight: 700;
}

.slide-content p {
	font-size: 16px;
	color: rgba(255, 255, 255, 0.9);
	line-height: 1.6;
}

.slider-controls {
	position: absolute;
	bottom: 20px;
	left: 50%;
	transform: translateX(-50%);
	display: flex;
	gap: 10px;
	align-items: center;
}

.slider-btn {
	width: 32px;
	height: 32px;
	background: rgba(255, 255, 255, 0.2);
	border: 1px solid rgba(255, 255, 255, 0.5);
	border-radius: 50%;
	color: white;
	cursor: pointer;
	display: flex;
	align-items: center;
	justify-content: center;
}

/* ========== 세 번째 페이지: 환율 정보 ========== */
.third-page {
	background: white;
	min-height: 100vh;
	display: flex;
	align-items: center;
	justify-content: center;
}

.exchange-container {
	max-width: 1200px;
	width: 90%;
	margin: 0 auto;
}

.exchange-title {
	text-align: center;
	font-size: 36px;
	color: #0f4c81;
	margin-top: -60px; /* 마이너스 값을 주어 제목을 위로 끌어올림 */
	margin-bottom: 100px;
	font-weight: 700;
}

.exchange-grid {
	display: grid;
	grid-template-columns: repeat(5, 1fr);
	gap: 20px;
}

.exchange-card {
	background: #f8f9fa;
	border-radius: 15px;
	padding: 20px;
	border: 1px solid #e0e0e0;
	text-align: center;
}

.exchange-flag {
	font-size: 40px;
	margin-bottom: 10px;
}

.exchange-country {
	font-size: 16px;
	color: #0f4c81;
	font-weight: 700;
}

.exchange-rate {
	font-size: 24px;
	font-weight: 700;
	margin: 5px 0;
}

.exchange-change {
	font-size: 14px;
	font-weight: 600;
}

.up {
	color: #ff6b6b;
}

.down {
	color: #51cf66;
}

.neutral {
	color: #adb5bd;
}

@media ( max-width : 1200px) {
	.kwater-layout {
		grid-template-columns: 1fr;
		grid-template-rows: auto;
		height: auto;
		padding: 20px;
	}
	.kwater-layout .main-slider {
		grid-row: auto;
		height: 400px;
	}
	.exchange-grid {
		grid-template-columns: repeat(2, 1fr);
	}
}

.login-btn {
    color: #0f4c81;
    font-size: 14px;
    font-weight: 600;
    text-decoration: none;
    padding: 6px 15px;
    border: 2px solid #0f4c81;
    border-radius: 8px;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 6px;
}

.login-btn:hover {
    background: #0f4c81;
    color: white;
}

.login-btn i {
    margin-right: 6px;
}

/* 드롭박스 전용 추가 스타일 */
.user-menu-wrapper {
    display: flex;
    align-items: center;
    gap: 12px;
}

.header-user-name {
    color: #0f4c81 !important;
    font-size: 15px;
    font-weight: 600;
    margin: 10px;
}

.user-menu-container { position: relative; display: flex; align-items: center; }

.menu-trigger {
    color: #333 !important;
    font-size: 22px;
    cursor: pointer;
    text-decoration: none;
}

.dropdown-content {
    display: none;
    position: absolute;
    right: 0;
    top: 40px;
    background-color: #ffffff !important;
    min-width: 190px;
    border: 1px solid #ddd;
    border-radius: 8px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.15);
    z-index: 2000;
}

.dropdown-info {
    padding: 15px;
    background-color: #f8f9fa;
    text-align: left;
}

.info-name {
    display: block;
    color: #333 !important;
    font-weight: bold;
    font-size: 15px;
}

.info-status { font-size: 11px; color: #888; }

.dropdown-divider { height: 1px; background-color: #eee; }

.dropdown-item {
    padding: 12px 18px;
    display: flex;
    align-items: center;
    color: #444 !important;
    text-decoration: none;
    font-size: 14px;
    transition: 0.2s;
}

.dropdown-item i { margin-right: 12px; width: 20px; text-align: center; color: #666; }

.dropdown-item:hover { background-color: #f1f1f1; }

.logout-item { color: #e74c3c !important; border-top: 1px solid #eee; }
.logout-item i { color: #e74c3c !important; }

.show { display: block !important; }

#beforeLogin, #afterLogin {
    display: flex;
    align-items: center;
    gap: 10px;
}

</style>
</head>

<body>
	<div class="scroll-indicator">
		<div class="scroll-dot active" data-label="메인" data-section="0"></div>
		<div class="scroll-dot" data-label="정보" data-section="1"></div>
		<div class="scroll-dot" data-label="환율" data-section="2"></div>
	</div>

	<header class="global-header">
		<div class="header-center-group">
			<a href="/" class="logo"><i class="fas fa-globe"></i> G-TCS</a>
		</div>
		
		<div class="header-right-area">
			<!-- 로그인 안했을 때 -->
			<div id="beforeLogin" style="display: none;">
				<a href="/member/auth/session/login" class="login-btn">
					<i class="fas fa-sign-in-alt"></i> 로그인
				</a>
			</div>
			
			<!-- 로그인 했을 때 -->
			<div id="afterLogin" style="display: none;">
				<div class="user-menu-wrapper">
					<span class="header-user-name" id="userName">00님</span>
					
					<div class="user-menu-container">
						<a href="javascript:void(0);" class="menu-trigger" onclick="toggleUserMenu()">
							<i class="fa-solid fa-bars"></i>
						</a>
						
						<div id="userDropdown" class="dropdown-content">
							<div class="dropdown-info">
								<span class="info-name" id="dropdownUserName">00님</span>
								<span class="info-status">Logged in</span>
							</div>
							<div class="dropdown-divider"></div>
							<a href="/client/member/memberdetail/detail" class="dropdown-item">
								<i class="fa-solid fa-circle-user"></i> 회원 상세 정보
							</a>
							<a href="javascript:void(0);" class="dropdown-item logout-item" onclick="handleLogout()">
								<i class="fa-solid fa-right-from-bracket"></i> 로그아웃
							</a>
						</div>
					</div>
				</div>
			</div>
		</div>
	</header>

	<div class="main-body">
		<main class="content-area">
			<div class="first-page snap-section" data-section="0">
				<div class="stars" id="stars"></div>
				<div class="hero-section">
					<div class="hero-title">
						빠르고 정확한 통관 서비스로 <br> 신뢰받는 관세 행정 시스템
					</div>
				</div>
				<div class="bottom-icon-bar">
					<div class="icon-scroll-wrapper">
						<div class="icon-scroll-container">
							<div class="icons-horizontal">
								<a href="/client/ims/imswrite/importBase" class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-file-import"></i>
									</div> <span class="icon-box-text">수입신고</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-file-export"></i>
									</div> <span class="icon-box-text">수출신고</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-truck-fast"></i>
									</div> <span class="icon-box-text">화물진행정보</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-file-invoice-dollar"></i>
									</div> <span class="icon-box-text">세금납부</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-pen-to-square"></i>
									</div> <span class="icon-box-text">보완/정정</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-hand-holding-dollar"></i>
									</div> <span class="icon-box-text">환급신청</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-clipboard-check"></i>
									</div> <span class="icon-box-text">요건확인</span></a> <a href="#"
									class="icon-box"><div class="icon-box-icon">
										<i class="fa-solid fa-print"></i>
									</div> <span class="icon-box-text">증명서서식</span></a>
							</div>
						</div>
					</div>
				</div>
			</div>
			<div class="second-page snap-section" data-section="1">
				<div class="kwater-layout">
					<div class="ceo-card">
						<h3>📢 공지사항</h3>
						<ul>
							<li><span>[공지] 시스템 점검 안내</span><span class="date">01.18</span></li>
							<li><span>2026년 관세사 시험 공고</span><span class="date">01.15</span></li>
							<li><span>설 명절 특별지원 대책</span><span class="date">01.10</span></li>
							<li><span>개인통관부호 검증 강화</span><span class="date">01.05</span></li>
							<li><span>연말정산 납부내역 조회</span><span class="date">01.02</span></li>
						</ul>
					</div>
					<div class="strategy-card">
						<h3>📋 행정예고</h3>
						<ul>
							<li><span>수입통관 고시 개정안</span><span class="date">01.17</span></li>
							<li><span>관세법 시행령 입법예고</span><span class="date">01.12</span></li>
							<li><span>보세판매장 고시 행정예고</span><span class="date">01.08</span></li>
							<li><span>FTA 이행 관세법 특례</span><span class="date">12.28</span></li>
						</ul>
					</div>
					<div class="main-slider">
						<div class="slide active">
							<div class="slide-content">
								<h2>안전한 관세 국경 관리</h2>
								<p>수출입 물류의 투명성과 국가 경제 안정을 확보합니다</p>
							</div>
						</div>
						<div class="slide">
							<div class="slide-content">
								<h2>신속한 통관 물류 지원</h2>
								<p>기업의 경쟁력을 높이는 스마트 서비스</p>
							</div>
						</div>
						<div class="slider-controls">
							<button class="slider-btn" onclick="prevSlide()">◀</button>
							<button class="slider-btn" onclick="nextSlide()">▶</button>
						</div>
					</div>
					<div class="location-card">
						<h3>💬 민원사항 (Q&A)</h3>
						<ul>
							<li><span>해외직구 반품 환급 절차</span><span class="date">01.18</span></li>
							<li><span>통관부호 도용 신고</span><span class="date">01.18</span></li>
							<li><span>수입신고 수리 후 정정</span><span class="date">01.17</span></li>
							<li><span>이사화물 통관 비용</span><span class="date">01.16</span></li>
						</ul>
					</div>
					<div class="sns-card">
						<h3>📋 통관절차 안내</h3>
						<ul>
							<li><span>1. 수입신고서 제출</span></li>
							<li><span>2. 서류 심사 및 세액 결정</span></li>
							<li><span>3. 관세 및 부가세 납부</span></li>
							<li><span>4. 물품 검사 및 반출</span></li>
						</ul>
					</div>
				</div>
			</div>

			<!-- 세 번째 페이지: 환율 정보 -->
			<div class="third-page snap-section" data-section="2">
				<div class="exchange-container">
					<h2 class="exchange-title">실시간 환율 정보</h2>
					<div class="exchange-grid">
						<div class="exchange-card">
							<div class="exchange-flag">🇺🇸</div>
							<div class="exchange-country">미국 (USD)</div>
							<div class="exchange-rate">1,420.50</div>
							<div class="exchange-change up">▲ 5.00</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇯🇵</div>
							<div class="exchange-country">일본 (JPY 100)</div>
							<div class="exchange-rate">950.20</div>
							<div class="exchange-change down">▼ 2.10</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇪🇺</div>
							<div class="exchange-country">유럽연합 (EUR)</div>
							<div class="exchange-rate">1,510.30</div>
							<div class="exchange-change neutral">- 0.00</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇨🇳</div>
							<div class="exchange-country">중국 (CNY)</div>
							<div class="exchange-rate">195.40</div>
							<div class="exchange-change up">▲ 0.50</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇬🇧</div>
							<div class="exchange-country">영국 (GBP)</div>
							<div class="exchange-rate">1,785.40</div>
							<div class="exchange-change up">▲ 3.20</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇭🇰</div>
							<div class="exchange-country">홍콩 (HKD)</div>
							<div class="exchange-rate">182.50</div>
							<div class="exchange-change up">▲ 0.20</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇨🇦</div>
							<div class="exchange-country">캐나다 (CAD)</div>
							<div class="exchange-rate">1,050.10</div>
							<div class="exchange-change down">▼ 3.50</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇦🇺</div>
							<div class="exchange-country">호주 (AUD)</div>
							<div class="exchange-rate">920.80</div>
							<div class="exchange-change up">▲ 1.50</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇨🇭</div>
							<div class="exchange-country">스위스 (CHF)</div>
							<div class="exchange-rate">1,610.20</div>
							<div class="exchange-change neutral">- 0.00</div>
						</div>

						<div class="exchange-card">
							<div class="exchange-flag">🇸🇬</div>
							<div class="exchange-country">싱가포르 (SGD)</div>
							<div class="exchange-rate">1,065.40</div>
							<div class="exchange-change up">▲ 2.10</div>
						</div>
					</div>
				</div>
			</div>
		</main>
	</div>
	
	<script>
	function parseJwt(token) {
		  try {
		    const base64Url = token.split('.')[1];
		    const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
		    const jsonPayload = decodeURIComponent(
		      atob(base64).split('').map(function(c) {
		        return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
		      }).join('')
		    );
		    return JSON.parse(jsonPayload);
		  } catch (error) {
		    console.error('토큰 파싱 오류:', error);
		    return null;
		  }
		}
	
	// ========== 로그인 상태 확인 및 UI 업데이트 ==========
function updateUserUI() {
  const token = localStorage.getItem('accessToken');
  
  const beforeLogin = document.getElementById('beforeLogin');
  const afterLogin = document.getElementById('afterLogin');
  const userName = document.getElementById('userName');
  const dropdownUserName = document.getElementById('dropdownUserName');
  
  if (token) {
    const payload = parseJwt(token);
    
    if (payload && payload.realUser) {
      const memName = payload.realUser.memName;
      
      beforeLogin.style.display = 'none';
      afterLogin.style.display = 'flex';
      userName.textContent = memName + '님';  // ✅ memName 사용
      dropdownUserName.textContent = memName + '님';  // ✅ memName 사용
      
      // axios 기본 헤더 설정
      axios.defaults.headers.common['Authorization'] = 'Bearer ' + token;
    } else {
      // 토큰이 유효하지 않음
      beforeLogin.style.display = 'flex';
      afterLogin.style.display = 'none';
    }
  } else {
    // 로그인 안되어 있음
    beforeLogin.style.display = 'flex';
    afterLogin.style.display = 'none';
  }
}

	// ========== 로그아웃 처리 ==========
	function handleLogout() {
	  if (confirm('로그아웃 하시겠습니까?')) {
	    localStorage.removeItem('accessToken');
// 	    localStorage.removeItem('userInfo');
	    alert('로그아웃 되었습니다.');
	    location.reload();
	  }
	}

	// ========== 페이지 로드 시 실행 ==========
	document.addEventListener('DOMContentLoaded', function() {
	  updateUserUI();
	});

	// 드롭다운 토글
	function toggleUserMenu() {
	    document.getElementById("userDropdown").classList.toggle("show");
	}

	// 외부 클릭 시 닫기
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
	
      function createStars() {
        const starsContainer = document.getElementById('stars');
        for (let i = 0; i < 100; i++) {
          const star = document.createElement('div');
          star.className = 'star';
          star.style.left = Math.random() * 100 + '%';
          star.style.top = Math.random() * 100 + '%';
          star.style.animationDelay = Math.random() * 3 + 's';
          starsContainer.appendChild(star);
        }
      }
      createStars();

      // 슬라이더
      let slideIndex = 1;
      function showSlides(n) {
        let slides = document.getElementsByClassName("slide");
        if (n > slides.length) slideIndex = 1;
        if (n < 1) slideIndex = slides.length;
        for (let i = 0; i < slides.length; i++) slides[i].style.display = "none";
        slides[slideIndex-1].style.display = "flex";
      }

      function nextSlide() { showSlides(++slideIndex); }
      function prevSlide() { showSlides(--slideIndex); }

      const scrollDots = document.querySelectorAll('.scroll-dot');
      const sections = document.querySelectorAll('.snap-section');

      window.addEventListener('scroll', () => {
        let current = 0;
        sections.forEach((s, i) => { if (pageYOffset >= s.offsetTop - 100) current = i; });
        scrollDots.forEach((d, i) => d.classList.toggle('active', i === current));
      });

      scrollDots.forEach((d, i) => d.addEventListener('click', () => sections[i].scrollIntoView({ behavior: 'smooth' })));
    </script>
</body>
</html>