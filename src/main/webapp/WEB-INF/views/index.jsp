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
   right: 32px;
   top: 50%;
   transform: translateY(-50%);
   z-index: 999;
   display: flex;
   flex-direction: column;
   align-items: center;
   gap: 0;
}

/* 세로 연결선 */
.scroll-indicator::before {
   content: '';
   position: absolute;
   top: 8px;
   bottom: 8px;
   left: 50%;
   transform: translateX(-50%);
   width: 2px;
   background: rgba(15, 76, 129, 0.1);
   border-radius: 1px;
   z-index: 0;
}

/* 진행 트랙 (활성 구간까지 채워지는 선) */
.scroll-track-fill {
   position: absolute;
   top: 8px;
   left: 50%;
   transform: translateX(-50%);
   width: 2px;
   background: linear-gradient(180deg, #0f4c81, #2980b9);
   border-radius: 1px;
   z-index: 1;
   transition: height 0.4s cubic-bezier(0.4, 0, 0.2, 1);
   height: 0;
}

.scroll-dot {
   width: 16px;
   height: 16px;
   border-radius: 50%;
   background: #ffffff;
   cursor: pointer;
   transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
   position: relative;
   border: 2.5px solid rgba(15, 76, 129, 0.2);
   z-index: 2;
   margin: 14px 0;
}

.scroll-dot:hover {
   border-color: #0f4c81;
   transform: scale(1.15);
   box-shadow: 0 0 0 4px rgba(15, 76, 129, 0.08);
}

.scroll-dot.active {
   width: 16px;
   height: 16px;
   background: #0f4c81;
   border: 2.5px solid #0f4c81;
   box-shadow: 0 0 0 5px rgba(15, 76, 129, 0.12), 0 0 12px rgba(15, 76, 129, 0.2);
   transform: scale(1.1);
}

/* 활성 점 내부 펄스 */
.scroll-dot.active::before {
   content: '';
   position: absolute;
   top: 50%;
   left: 50%;
   transform: translate(-50%, -50%);
   width: 6px;
   height: 6px;
   background: #ffffff;
   border-radius: 50%;
   animation: dotPulse 2s ease-in-out infinite;
}

@keyframes dotPulse {
   0%, 100% { opacity: 1; transform: translate(-50%, -50%) scale(1); }
   50% { opacity: 0.7; transform: translate(-50%, -50%) scale(0.8); }
}

/* 라벨 툴팁 */
.scroll-dot::after {
    content: attr(data-label);
    position: absolute;
    right: 30px;
    top: 50%;
    transform: translateY(-50%) translateX(6px);
    white-space: nowrap;
    font-size: 13px;
    font-weight: 600;
    color: #ffffff;
    background: #0f4c81;
    padding: 5px 14px;
    border-radius: 6px;
    opacity: 0;
    pointer-events: none;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    box-shadow: 0 2px 10px rgba(15, 76, 129, 0.25);
    letter-spacing: 0.3px;
}

/* 툴팁 화살표 */
.scroll-dot .tooltip-arrow {
    display: none;
}

.scroll-dot:hover::after,
.scroll-dot.active::after {
    opacity: 1;
    transform: translateY(-50%) translateX(0);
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

/* ========== 첫 번째 페이지: 모던 관세청 배경 ========== */
.first-page {
    background: #0b1a33;
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    align-items: center;
    position: relative;
    overflow: hidden;
}

/* 메시 그래디언트 오브 1 - 상단 우측 */
.first-page::before {
    content: '';
    position: absolute;
    top: -15%;
    right: -10%;
    width: 55vw;
    height: 55vw;
    max-width: 800px;
    max-height: 800px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(30, 100, 200, 0.35) 0%, rgba(20, 70, 160, 0.15) 40%, transparent 70%);
    filter: blur(60px);
    pointer-events: none;
    animation: meshFloat1 12s ease-in-out infinite;
}

/* 메시 그래디언트 오브 2 - 하단 좌측 */
.first-page::after {
    content: '';
    position: absolute;
    bottom: -10%;
    left: -8%;
    width: 50vw;
    height: 50vw;
    max-width: 700px;
    max-height: 700px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(0, 180, 220, 0.2) 0%, rgba(0, 120, 200, 0.1) 40%, transparent 70%);
    filter: blur(80px);
    pointer-events: none;
    animation: meshFloat2 15s ease-in-out infinite;
}

@keyframes meshFloat1 {
    0%, 100% { transform: translate(0, 0) scale(1); }
    50% { transform: translate(-30px, 20px) scale(1.05); }
}

@keyframes meshFloat2 {
    0%, 100% { transform: translate(0, 0) scale(1); }
    50% { transform: translate(20px, -25px) scale(1.08); }
}

/* 그리드 패턴 오버레이 */
.grid-overlay {
    position: absolute;
    inset: 0;
    background-image:
        linear-gradient(rgba(255,255,255,0.02) 1px, transparent 1px),
        linear-gradient(90deg, rgba(255,255,255,0.02) 1px, transparent 1px);
    background-size: 80px 80px;
    pointer-events: none;
    mask-image: radial-gradient(ellipse 70% 60% at 50% 50%, black, transparent);
    -webkit-mask-image: radial-gradient(ellipse 70% 60% at 50% 50%, black, transparent);
}

/* 글로우 라인 - 수평 장식 */
.glow-line {
    position: absolute;
    top: 38%;
    left: 0;
    width: 100%;
    height: 1px;
    background: linear-gradient(90deg, transparent 0%, rgba(80, 160, 255, 0.15) 20%, rgba(80, 160, 255, 0.3) 50%, rgba(80, 160, 255, 0.15) 80%, transparent 100%);
    pointer-events: none;
    animation: glowPulse 4s ease-in-out infinite;
}

.glow-line::after {
    content: '';
    position: absolute;
    top: -3px;
    left: 0;
    width: 100%;
    height: 7px;
    background: linear-gradient(90deg, transparent 0%, rgba(80, 160, 255, 0.05) 20%, rgba(80, 160, 255, 0.1) 50%, rgba(80, 160, 255, 0.05) 80%, transparent 100%);
    filter: blur(4px);
}

@keyframes glowPulse {
    0%, 100% { opacity: 0.6; }
    50% { opacity: 1; }
}

/* 부유하는 입자들 */
.particle {
    position: absolute;
    width: 3px;
    height: 3px;
    background: rgba(120, 180, 255, 0.4);
    border-radius: 50%;
    pointer-events: none;
    animation: particleFloat linear infinite;
}

@keyframes particleFloat {
    0% { transform: translateY(0) translateX(0); opacity: 0; }
    10% { opacity: 1; }
    90% { opacity: 1; }
    100% { transform: translateY(-100vh) translateX(30px); opacity: 0; }
}

/* 코너 장식 - 기하학적 프레임 */
.corner-decor {
    position: absolute;
    width: 120px;
    height: 120px;
    pointer-events: none;
    opacity: 0.15;
}

.corner-decor.top-left {
    top: 100px;
    left: 50px;
    border-top: 2px solid rgba(80, 160, 255, 0.8);
    border-left: 2px solid rgba(80, 160, 255, 0.8);
}

.corner-decor.bottom-right {
    bottom: 120px;
    right: 50px;
    border-bottom: 2px solid rgba(80, 160, 255, 0.8);
    border-right: 2px solid rgba(80, 160, 255, 0.8);
}

.hero-section {
   flex: 1;
   display: flex;
   flex-direction: column;
   justify-content: center;
   align-items: center;
   text-align: center;
   padding: 60px 40px;
   position: relative;
   z-index: 2;
}

/* 서브타이틀 */
.hero-subtitle {
    font-size: 15px;
    color: rgba(120, 180, 255, 0.8);
    letter-spacing: 6px;
    text-transform: uppercase;
    margin-bottom: 24px;
    font-weight: 500;
    animation: subtitleIn 1s ease 0.3s both;
}

@keyframes subtitleIn {
    from { opacity: 0; transform: translateY(10px); letter-spacing: 12px; }
    to { opacity: 1; transform: translateY(0); letter-spacing: 6px; }
}

.hero-title {
   font-size: 54px;
   color: white;
   font-weight: 800;
   line-height: 1.35;
   animation: titleIn 1s ease 0.5s both;
}

.hero-title .accent {
    background: linear-gradient(135deg, #60a5fa, #38bdf8, #22d3ee);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

@keyframes titleIn {
    from { opacity: 0; transform: translateY(20px); }
    to { opacity: 1; transform: translateY(0); }
}

/* 타이틀 아래 설명 텍스트 */
.hero-desc {
    font-size: 17px;
    color: rgba(200, 220, 255, 0.6);
    margin-top: 20px;
    font-weight: 400;
    line-height: 1.6;
    animation: titleIn 1s ease 0.7s both;
}

.bottom-icon-bar {
   width: 61%;
   max-width: 1400px;
   background: rgba(255, 255, 255, 0.97);
   backdrop-filter: blur(20px);
   border-radius: 20px;
   margin-bottom: 40px;
   padding: 30px 40px;
   box-shadow: 0 10px 50px rgba(0, 0, 0, 0.25), 0 0 0 1px rgba(255,255,255,0.1);
   position: relative;
   z-index: 2;
   animation: barIn 0.8s ease 0.9s both;
}

@keyframes barIn {
    from { opacity: 0; transform: translateY(30px); }
    to { opacity: 1; transform: translateY(0); }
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
   padding: 20px 10px;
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

/* ========== 두 번째 페이지 ========== */
.second-page {
    background: #f0f4f8;
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    overflow: hidden;
}

/* 미니멀 기하학 배경 장식 */
.second-page::before {
    content: '';
    position: absolute;
    top: -20%;
    right: -10%;
    width: 600px;
    height: 600px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(15, 76, 129, 0.04) 0%, transparent 70%);
    pointer-events: none;
}

.second-page::after {
    content: '';
    position: absolute;
    bottom: -15%;
    left: -5%;
    width: 500px;
    height: 500px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(41, 128, 185, 0.04) 0%, transparent 70%);
    pointer-events: none;
}

/* 두 번째 페이지 미세 그리드 배경 */
.second-page-grid {
    position: absolute;
    inset: 0;
    background-image:
        linear-gradient(rgba(15, 76, 129, 0.02) 1px, transparent 1px),
        linear-gradient(90deg, rgba(15, 76, 129, 0.02) 1px, transparent 1px);
    background-size: 60px 60px;
    pointer-events: none;
    mask-image: radial-gradient(ellipse 80% 70% at 50% 50%, black 30%, transparent 100%);
    -webkit-mask-image: radial-gradient(ellipse 80% 70% at 50% 50%, black 30%, transparent 100%);
}

/* 상단/하단 그라데이션 바 장식 */
.second-page-top-bar {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 3px;
    background: linear-gradient(90deg, transparent, #0f4c81, #2980b9, #0f4c81, transparent);
    opacity: 0.3;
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

.kwater-layout {
   max-width: 1300px;
   width: 95%;
   margin: 0 auto;
   display: grid;
   grid-template-columns: 400px 1fr 400px;
   grid-template-rows: 260px 260px;
   gap: 25px;
   height: auto;
   padding: 70px 0 40px 0;
}

.kwater-layout .ceo-card, .kwater-layout .strategy-card, .kwater-layout .location-card,
   .kwater-layout .sns-card {
   padding: 20px;
   box-shadow: 0 8px 30px rgba(0, 0, 0, 0.15);
   display: flex;
   flex-direction: column;
}

.kwater-layout .ceo-card {
   grid-column: 1;
   grid-row: 1;
   background: linear-gradient(135deg, #1a2845 0%, #2c3e5f 100%);
   color: white;
   border-radius: 40px 0 40px 0;
}

.kwater-layout .strategy-card {
   grid-column: 1;
   grid-row: 2;
   background: linear-gradient(135deg, #b8d9f5 0%, #9ac8f0 100%);
   border-radius: 40px 0 40px 0;
}

.kwater-layout .main-slider {
   grid-column: 2;
   grid-row: 1/3;
   background: linear-gradient(135deg, #1a2845 0%, #2c5282 100%);
   border-radius: 40px 40px 0 0;
   overflow: hidden;
   position: relative;
   box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
}

.kwater-layout .location-card {
   grid-column: 3;
   grid-row: 1;
   background: white;
   border-radius: 40px 0 40px 0;
}

.kwater-layout .sns-card {
   grid-column: 3;
   grid-row: 2;
   background: linear-gradient(135deg, #d4e7f7 0%, #c0ddf5 100%);
   border-radius: 40px 0 40px 0;
}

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

.kwater-layout li:hover span:first-child {
    text-decoration: underline;
}

.kwater-layout .date {
   opacity: 0.7;
   font-size: 15px;
}

.main-slider .slide {
   display: none;
   padding: 0;
   min-height: 100%;
   align-items: center;
   justify-content: center;
   text-align: center;
}

.main-slider .slide.active {
   display: block;
   width: 100%;
    height: 100%;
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


/* ========== 세 번째 페이지: 환율 정보 ========== */
.third-page {
   background: #f0f4f8;
   min-height: 100vh;
   display: flex;
   align-items: center;
   justify-content: center;
   position: relative;
   overflow: hidden;
}

/* 세 번째 페이지 배경 장식 */
.third-page::before {
    content: '';
    position: absolute;
    top: 10%;
    left: -5%;
    width: 450px;
    height: 450px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(15, 76, 129, 0.05) 0%, transparent 70%);
    pointer-events: none;
}

.third-page::after {
    content: '';
    position: absolute;
    bottom: 5%;
    right: -8%;
    width: 550px;
    height: 550px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(41, 128, 185, 0.05) 0%, transparent 70%);
    pointer-events: none;
}

/* 세 번째 페이지 그리드 */
.third-page-grid {
    position: absolute;
    inset: 0;
    background-image:
        linear-gradient(rgba(15, 76, 129, 0.015) 1px, transparent 1px),
        linear-gradient(90deg, rgba(15, 76, 129, 0.015) 1px, transparent 1px);
    background-size: 60px 60px;
    pointer-events: none;
    mask-image: radial-gradient(ellipse 80% 70% at 50% 50%, black 30%, transparent 100%);
    -webkit-mask-image: radial-gradient(ellipse 80% 70% at 50% 50%, black 30%, transparent 100%);
}

/* 상단 그라데이션 바 */
.third-page-top-bar {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 3px;
    background: linear-gradient(90deg, transparent, #2980b9, #0f4c81, #2980b9, transparent);
    opacity: 0.25;
}

/* 하단 코너 장식 */
.third-page-corner {
    position: absolute;
    width: 80px;
    height: 80px;
    pointer-events: none;
    opacity: 0.08;
}

.third-page-corner.tl {
    top: 60px;
    left: 60px;
    border-top: 2px solid #0f4c81;
    border-left: 2px solid #0f4c81;
}

.third-page-corner.br {
    bottom: 60px;
    right: 60px;
    border-bottom: 2px solid #0f4c81;
    border-right: 2px solid #0f4c81;
}

.exchange-container {
   max-width: 1200px;
   width: 90%;
   margin: 0 auto;
   position: relative;
   z-index: 2;
}

.exchange-title {
   text-align: center;
   font-size: 36px;
   color: #0f4c81;
   margin-top: -60px;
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
    color: #0f4c81;
    font-size: 15px;
    font-weight: 600;
    margin: 10px;
}

.user-menu-container { position: relative; display: flex; align-items: center; }

.menu-trigger {
    color: #333;
    font-size: 22px;
    cursor: pointer;
    text-decoration: none;
}

.dropdown-content {
    display: none;
    position: absolute;
    right: 0;
    top: 40px;
    background-color: #ffffff;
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
    color: #333;
    font-weight: bold;
    font-size: 15px;
}

.info-status { font-size: 11px; color: #888; }

.dropdown-divider { height: 1px; background-color: #eee; }

.dropdown-item {
    padding: 12px 18px;
    display: flex;
    align-items: center;
    color: #444;
    text-decoration: none;
    font-size: 14px;
    transition: 0.2s;
}

.dropdown-item i { margin-right: 12px; width: 20px; text-align: center; color: #666; }

.dropdown-item:hover { background-color: #f1f1f1; }

.logout-item { color: #e74c3c; border-top: 1px solid #eee; }
.logout-item i { color: #e74c3c; }

.show { display: block; }

#beforeLogin, #afterLogin {
    display: flex;
    align-items: center;
    gap: 10px;
}

</style>
</head>

<body>
   <div class="scroll-indicator">
      <div class="scroll-track-fill" id="scrollTrackFill"></div>
      <div class="scroll-dot active" data-label="메인" data-section="0"></div>
      <div class="scroll-dot" data-label="G-TCS" data-section="1"></div>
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
            
            <!-- 배경 장식 요소들 -->
            <div class="grid-overlay"></div>
            <div class="glow-line"></div>
            <div class="corner-decor top-left"></div>
            <div class="corner-decor bottom-right"></div>
            
            <div class="hero-section">
               <div class="hero-subtitle">Global Trade Compliance & Logistics System</div>
               <div class="hero-title">
                  빠르고 정확한 <span class="accent">통관 서비스</span>로 <br> 신뢰받는 관세 행정 시스템
               </div>
               <div class="hero-desc">대한민국 관세행정의 디지털 혁신, G-TCS가 함께합니다</div>
            </div>
            <div class="bottom-icon-bar">
               <div class="icon-scroll-wrapper">
                  <div class="icon-scroll-container">
                     <div class="icons-horizontal">
                        <a href="/client/member/dashboard/dashboard" id="link-dashboard" class="icon-box"><div class="icon-box-icon">
                              <i class="fa-solid fa-table-cells-large"></i>
                           </div> <span class="icon-box-text">대시보드</span></a>
                           
                        <a href="/client/ims/imswrite/importBase" id="link-import" class="icon-box"><div class="icon-box-icon">
                              <i class="fa-solid fa-file-import"></i>
                           </div> <span class="icon-box-text">수입신고</span></a> 
                           
                           <a href="/client/exp/expwrite/exportBase" id="link-export" class="icon-box"><div class="icon-box-icon">
                              <i class="fa-solid fa-file-export"></i>
                           </div> <span class="icon-box-text">수출신고</span></a> 
                           
                           <a href="/client/cargo/status/list" id="link-cargo" class="icon-box"><div class="icon-box-icon">
                              <i class="fa-solid fa-truck-fast"></i>
                           </div> <span class="icon-box-text">화물진행정보</span></a> 
                           
                           <a href="/client/cargo/status/damagelist" id="link-damage" class="icon-box"><div class="icon-box-icon">
                              <i class="fa-solid fa-triangle-exclamation"></i>
                           </div> <span class="icon-box-text">화물예외처리현황</span></a> 
                           
                           <a id="link-pay-waiting" class="icon-box"><div class="icon-box-icon">
						   		<i class="fa-solid fa-file-invoice-dollar"></i>
						   </div><span class="icon-box-text">세금납부</span></a>
							
						   <a id="link-import-supp" class="icon-box"><div class="icon-box-icon">
						   		<i class="fa-solid fa-file-pen"></i>
						   </div><span class="icon-box-text">수입보완정정</span></a>
							
						   <a id="link-export-supp" class="icon-box"><div class="icon-box-icon">
						   		<i class="fa-solid fa-file-circle-check"></i>
						   </div><span class="icon-box-text">수출보완정정</span></a>
                     </div>
                  </div>
               </div>
            </div>
         </div>
         <div class="second-page snap-section" data-section="1">
         <!-- 두 번째 페이지 배경 장식 -->
         <div class="second-page-grid"></div>
         <div class="second-page-top-bar"></div>
         
         <div style="position:absolute; top:100px; left:50%; transform:translateX(-50%); display:flex; flex-direction:column; align-items:center; gap:10px; z-index:10;">
             <a href="/" style="display:flex; flex-direction:column; align-items:center; gap:10px; text-decoration:none;">
             <i class="fas fa-globe" style="color:#0f4c81; font-size:30px;"></i>
             <span style="font-size:40px; font-weight:900; color:#0f4c81;">G-TCS</span>
             </a>
         </div>
            <div class="kwater-layout">
               <div class="ceo-card">
                  <h3>📢 공지사항</h3>
                  <ul id="noticeList"></ul>
               </div>
               <div class="strategy-card">
                  <h3>📋 행정예고</h3>
                  <ul id="announcementList"></ul>
               </div>
               <div class="main-slider">
                <div class="slide active">
                    <iframe 
                        width="100%" 
                        height="100%" 
                        src="https://www.youtube.com/embed/NI0iiTu7pz0" 
                        frameborder="0" 
                        allowfullscreen
                        style="display:block;">
                    </iframe>
                </div>
            </div>
               <div class="location-card">
                  <h3>💬 민원사항 (Q&A)</h3>
                  <ul id="complaintList"></ul>
               </div>
               <div class="sns-card" style="padding:18px; overflow:hidden; display:flex; flex-direction:column; background: linear-gradient(135deg, #1a2845 0%, #2d4a8a 60%, #1e6bb8 100%); position:relative;">
    <!-- 배경 장식 원 -->
    <div style="position:absolute; top:-30px; right:-30px; width:120px; height:120px; border-radius:50%; background:rgba(255,255,255,0.05);"></div>
    <div style="position:absolute; bottom:-20px; left:60px; width:80px; height:80px; border-radius:50%; background:rgba(255,255,255,0.05);"></div>

    <h3 style="margin-bottom:5px; font-size:22px; font-weight:700; color:#ffffff; padding-left:8px; padding-top:20px; letter-spacing:1px;">
        <span style="color:#7eb8f7;">G-TCS</span> SNS
    </h3>
    <p style="font-size:11px; color:rgba(255,255,255,0.6); padding-left:8px; margin-bottom:10px; letter-spacing:0.5px;">관세청 공식 소셜미디어</p>

    <div style="display:flex; flex:1; align-items:center;">
        <div style="display:flex; flex-direction:column; gap:12px; margin-top:-30px;">
            <div style="display:flex; gap:12px;">
                <a href="https://www.youtube.com/@%EB%8C%80%ED%95%9C%EB%AF%BC%EA%B5%AD%EA%B4%80%EC%84%B8%EC%B2%AD" target="_blank" style="width:52px; height:52px; border-radius:50%; background:#FF0000; display:flex; align-items:center; justify-content:center; text-decoration:none; transition:transform 0.2s; box-shadow:0 3px 8px rgba(0,0,0,0.3);" onmouseover="this.style.transform='scale(1.1)'" onmouseout="this.style.transform='scale(1)'">
                    <i class="fab fa-youtube" style="color:white; font-size:22px;"></i>
                </a>
                <a href="https://www.facebook.com/ftacustoms" target="_blank" style="width:52px; height:52px; border-radius:50%; background:#1877F2; display:flex; align-items:center; justify-content:center; text-decoration:none; transition:transform 0.2s; box-shadow:0 3px 8px rgba(0,0,0,0.3);" onmouseover="this.style.transform='scale(1.1)'" onmouseout="this.style.transform='scale(1)'">
                    <i class="fab fa-facebook-f" style="color:white; font-size:22px;"></i>
                </a>
                <a href="https://www.instagram.com/korea_customs/" target="_blank" style="width:52px; height:52px; border-radius:50%; background:radial-gradient(circle at 30% 107%, #fdf497 0%, #fdf497 5%, #fd5949 45%, #d6249f 60%, #285AEB 90%); display:flex; align-items:center; justify-content:center; text-decoration:none; transition:transform 0.2s; box-shadow:0 3px 8px rgba(0,0,0,0.3);" onmouseover="this.style.transform='scale(1.1)'" onmouseout="this.style.transform='scale(1)'">
                    <i class="fab fa-instagram" style="color:white; font-size:22px;"></i>
                </a>
            </div>
            <div style="display:flex; gap:12px;">
                <a href="https://blog.naver.com/k_customs" target="_blank" style="width:52px; height:52px; border-radius:50%; background:#03C75A; display:flex; align-items:center; justify-content:center; text-decoration:none; transition:transform 0.2s; box-shadow:0 3px 8px rgba(0,0,0,0.3);" onmouseover="this.style.transform='scale(1.1)'" onmouseout="this.style.transform='scale(1)'">
                    <span style="color:white; font-size:20px; font-weight:900; font-family:Arial;">N</span>
                </a>
                <a href="https://pf.kakao.com/_Xfuxcj" target="_blank" style="width:52px; height:52px; border-radius:50%; background:#FEE500; display:flex; align-items:center; justify-content:center; text-decoration:none; transition:transform 0.2s; box-shadow:0 3px 8px rgba(0,0,0,0.3);" onmouseover="this.style.transform='scale(1.1)'" onmouseout="this.style.transform='scale(1)'">
                    <span style="color:#3A1D1D; font-size:18px; font-weight:900; font-family:Arial;">K</span>
                </a>
            </div>
        </div>
        <div style="flex:1; display:flex; align-items:flex-start; justify-content:center; padding-top:0px;">
            <img src="/images/character.png" style="max-height:270px; max-width:100%; object-fit:contain; margin-top:-90px; margin-left:20px;">
        </div>
    </div>
</div>
            </div>
         </div>

         <!-- 세 번째 페이지: 환율 정보 -->
         <div class="third-page snap-section" data-section="2">
            <!-- 세 번째 페이지 배경 장식 -->
            <div class="third-page-grid"></div>
            <div class="third-page-top-bar"></div>
            <div class="third-page-corner tl"></div>
            <div class="third-page-corner br"></div>
            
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
  
  const beforeLogin = document.querySelector('#beforeLogin');
  const afterLogin = document.querySelector('#afterLogin');
  const userName = document.querySelector('#userName');
  const dropdownUserName = document.querySelector('#dropdownUserName');
  
  if (token) {
    const payload = parseJwt(token);
    
    if (payload && payload.realUser) {
      const memName = payload.realUser.memName;
      
      beforeLogin.style.display = 'none';
      afterLogin.style.display = 'flex';
      userName.textContent = memName + '님';  
      dropdownUserName.textContent = memName + '님';  
      
      axios.defaults.headers.common['Authorization'] = 'Bearer ' + token;
    } else {
      beforeLogin.style.display = 'flex';
      afterLogin.style.display = 'none';
    }
  } else {
    beforeLogin.style.display = 'flex';
    afterLogin.style.display = 'none';
  }
}

   // ========== 로그아웃 처리 ==========
   function handleLogout() {
     if (confirm('로그아웃 하시겠습니까?')) {
       localStorage.removeItem('accessToken');
       alert('로그아웃 되었습니다.');
       location.reload();
     }
   }

   // ========== 페이지 로드 시 실행 ==========
   document.addEventListener('DOMContentLoaded', function() {
     updateUserUI();
     loadBoardList('공지사항', 'noticeList', 5, '/client/information/notice/noticedetail');
     loadBoardList('행정예고', 'announcementList', 5, '/client/information/announcement/announcement_detail');
     loadBoardList('민원사항', 'complaintList', 5, '/client/information/complaint/complaint_detail');
     
     // 파티클 생성
     createParticles();
     
     const protectedLinks = [
    	    'link-dashboard', 'link-import', 'link-export',
    	    'link-cargo', 'link-damage',
    	    'link-pay-waiting', 'link-import-supp', 'link-export-supp'
    	];
    	protectedLinks.forEach(function(id) {
    	    const el = document.querySelector('#' + id);
    	    if (!el) return;
    	    el.addEventListener('click', function(e) {
    	        if (!localStorage.getItem('accessToken')) {
    	            e.preventDefault();
    	            alert('로그인 후 확인할 수 있습니다.');
    	        }
    	    });
    	});
     
     // 세금 납부 및 수입/수출 링크 연결 부분
  	// 1. 오늘 날짜 구하기 (YYYY-MM-DD)
     const d = new Date();
     const year = d.getFullYear();
     const month = String(d.getMonth() + 1).padStart(2, '0');
     const day = String(d.getDate()).padStart(2, '0');
     const todayStr = `${year}-${month}-${day}`;

     // 2. 세금납부 링크 주소 세팅
     const payWaitingBtn = document.querySelector('#link-pay-waiting');
     if(payWaitingBtn) {
         payWaitingBtn.href = `/client/ims/status/list?status=PAY_WAITING&startDate=${todayStr}&endDate=${todayStr}`;
     }

     // 3. 수입보완정정 링크 주소 세팅
     const importSuppBtn = document.querySelector('#link-import-supp');
     if(importSuppBtn) {
         importSuppBtn.href = `/client/ims/status/list?status=SUPPLEMENT&startDate=${todayStr}&endDate=${todayStr}`;
     }

     // 4. 수출보완정정 링크 주소 세팅
     const exportSuppBtn = document.querySelector('#link-export-supp');
     if(exportSuppBtn) {
         exportSuppBtn.href = `/client/exp/status/list?status=SUPPLEMENT&startDate=${todayStr}&endDate=${todayStr}`;
     }
   });
   
   // ========== 부유 파티클 생성 ==========
   function createParticles() {
       const firstPage = document.querySelector('.first-page');
       if (!firstPage) return;
       
       for (let i = 0; i < 20; i++) {
           const particle = document.createElement('div');
           particle.className = 'particle';
           particle.style.left = Math.random() * 100 + '%';
           particle.style.top = (60 + Math.random() * 40) + '%';
           particle.style.animationDuration = (8 + Math.random() * 12) + 's';
           particle.style.animationDelay = (Math.random() * 10) + 's';
           particle.style.width = (2 + Math.random() * 2) + 'px';
           particle.style.height = particle.style.width;
           particle.style.opacity = 0.2 + Math.random() * 0.4;
           firstPage.appendChild(particle);
       }
   }

   // 드롭다운 토글
   function toggleUserMenu() {
       document.querySelector("#userDropdown").classList.toggle("show");
   }

   // 외부 클릭 시 닫기
   window.addEventListener('click', function(event) {
       if (!event.target.matches('.menu-trigger') && !event.target.matches('.fa-bars')) {
           const dropdowns = document.querySelectorAll('.dropdown-content');
           for (let i = 0; i < dropdowns.length; i++) {
               const openDropdown = dropdowns[i];
               if (openDropdown.classList.contains('show')) {
                   openDropdown.classList.remove('show');
               }
           }
       }
   });

      // 슬라이더
      let slideIndex = 1;
      function showSlides(n) {
        let slides = document.querySelectorAll('.slide');
        if (n > slides.length) slideIndex = 1;
        if (n < 1) slideIndex = slides.length;
        for (let i = 0; i < slides.length; i++) slides[i].style.display = "none";
        slides[slideIndex-1].style.display = "flex";
      }

      function nextSlide() { showSlides(++slideIndex); }
      function prevSlide() { showSlides(--slideIndex); }

   // ========== 게시판 데이터 로드 ==========
      async function loadBoardList(bdType, ulId, limit, detailUrl) {
    try {
        const token = localStorage.getItem('accessToken');
        const res = await axios.get('/rest/board/list', {
            params: { bdType: bdType }
        });
        
        const ul = document.querySelector('#' + ulId);
        const data = res.data.slice(0, limit);

        if (data.length === 0) {
            ul.innerHTML = '<li><span>등록된 게시글이 없습니다.</span></li>';
            return;
        }

        ul.innerHTML = data.map(function(item) {
            var date = item.bdRegdate ? item.bdRegdate.substring(5).replace('-', '.') : '';
            
            var clickAction;
            if (bdType === '공지사항') {
                clickAction = 'location.href=\'' + detailUrl + '?bdId=' + item.bdId + '\'';
            } else {
                var token = localStorage.getItem('accessToken');
                if (token) {
                    clickAction = 'location.href=\'' + detailUrl + '?bdId=' + item.bdId + '\'';
                } else {
                    clickAction = 'alert(\'로그인 후 확인할 수 있습니다.\')';
                }
            }
            
            return '<li style="cursor:pointer;" onclick="' + clickAction + '">'
                + '<span>' + item.bdTitle + '</span>'
                + '<span class="date">' + date + '</span>'
                + '</li>';
        }).join('');
    } catch (e) {
        console.error(bdType + ' 로드 실패:', e);
    }
}
   
      const scrollDots = document.querySelectorAll('.scroll-dot');
      const sections = document.querySelectorAll('.snap-section');
      const scrollTrackFill = document.querySelector('#scrollTrackFill');

      // 스크롤 트랙 채우기 업데이트
      function updateScrollTrack(activeIndex) {
          const dots = document.querySelectorAll('.scroll-dot');
          if (dots.length < 2) return;
          
          const firstDot = dots[0];
          const activeDot = dots[activeIndex];
          const indicator = document.querySelector('.scroll-indicator');
          
          const startY = firstDot.offsetTop + firstDot.offsetHeight / 2 - indicator.offsetTop;
          const endY = activeDot.offsetTop + activeDot.offsetHeight / 2 - indicator.offsetTop;
          
          scrollTrackFill.style.top = startY + 'px';
          scrollTrackFill.style.height = (endY - startY) + 'px';
      }

      window.addEventListener('scroll', () => {
        let current = 0;
        sections.forEach((s, i) => { if (pageYOffset >= s.offsetTop - 100) current = i; });
        scrollDots.forEach((d, i) => d.classList.toggle('active', i === current));
        updateScrollTrack(current);
      });

      scrollDots.forEach((d, i) => d.addEventListener('click', () => sections[i].scrollIntoView({ behavior: 'smooth' })));
      
      // 초기 트랙 설정
      setTimeout(() => updateScrollTrack(0), 100);
    </script>
</body>
</html>