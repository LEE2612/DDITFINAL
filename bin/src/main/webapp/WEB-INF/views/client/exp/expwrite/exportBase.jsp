<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>
<!DOCTYPE html>
<html>
<link rel="stylesheet"
	href="/css/shipper/exp/expwrite/exportDeclaration.css">
<main class="content-area">
	<div class="container">
		<div class="local-header">
			<h2>수출신고서</h2>
			<div class="breadcrumb">Home > 수출통관 > 수출신고서</div>
		</div>

		<div class="tab-header">
			<button class="tab-btn active" onclick="openTab(event, 'section1')">
				공통사항1</button>
			<button class="tab-btn" onclick="openTab(event, 'section2')">
				공통사항2</button>
			<button class="tab-btn" onclick="openTab(event, 'section3')">
				물품정보</button>
			<button class="tab-btn" onclick="openTab(event, 'section4')">
				첨부파일</button>
		</div>

		<form id="exportForm">
			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportCommon.jsp" />

			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportCommon2.jsp" />

			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportItemDetails.jsp" />

			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportAttachment.jsp" />

		</form>

		<div class="footer-btn-group"
			style="text-align: center; margin-top: 20px">

			<button type="button" class="btn-submit-main"
				onclick="submitDeclaration('SUBMIT')">전송</button>

			<button type="button" class="btn-reset-main" onclick="resetDeclaration()">삭제</button>
		</div>
	</div>
</main>
<script src="/js/shipper/exp/expwrite/exportDeclaration.js"></script>
</html>