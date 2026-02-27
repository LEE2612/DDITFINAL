<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<link rel="stylesheet"
	href="/css/shipper/ims/importreport/importstatusdetail.css">

<style>
/* 1. 기본 레이아웃 및 탭 */
.tab-navigation {
	display: flex;
	border-bottom: 2px solid #0f4c81;
	margin-bottom: 0;
	background: transparent;
	margin-top: 20px;
}

.tab-btn {
	padding: 12px 20px;
	background: #f8f9fa;
	border: 1px solid #ddd;
	border-bottom: none;
	cursor: pointer;
	font-weight: bold;
	color: #666;
	margin-right: 4px;
	border-radius: 5px 5px 0 0;
	transition: all 0.2s;
	font-size: 13px;
}

.tab-btn:hover {
	background: #e9ecef;
	color: #0f4c81;
}

.tab-btn.active {
	background: #0f4c81;
	color: #fff;
	border-color: #0f4c81;
}

.tab-pane {
	display: none;
	background: #fff;
	padding: 30px;
	border: 1px solid #ddd;
	border-top: none;
	animation: fadeIn 0.3s ease-in-out;
	min-height: 300px;
}

.tab-pane.active {
	display: block;
}

@
keyframes fadeIn {from { opacity:0;
	transform: translateY(5px);
}

to {
	opacity: 1;
	transform: translateY(0);
}

}

/* 2. 신고 정보 및 피드백 박스 */
.decl-info-box {
	background: #f8f9fa;
	border: 1px solid #dee2e6;
	border-left: 4px solid #0f4c81;
	padding: 15px 20px;
	margin: 15px 0;
	border-radius: 4px;
	display: flex;
	align-items: center;
	gap: 20px;
}

.decl-info-item {
	display: flex;
	align-items: center;
	gap: 10px;
}

.decl-info-label {
	font-size: 13px;
	color: #666;
	font-weight: 600;
}

.decl-info-value {
	font-size: 15px;
	color: #0f4c81;
	font-weight: bold;
	font-family: 'Courier New', monospace;
}

.customs-feedback-box {
	background-color: #fff3cd;
	border: 1px solid #ffecb5;
	border-left: 5px solid #fd7e14;
	padding: 20px;
	margin-bottom: 20px;
	border-radius: 4px;
	display: none;
}

.customs-feedback-box.error {
	border-left-color: #dc3545;
	background-color: #f8d7da;
	border-color: #f5c6cb;
}

.customs-feedback-box h4 {
	margin: 0 0 10px 0;
	font-size: 15px;
	font-weight: bold;
	display: flex;
	align-items: center;
	gap: 8px;
}

.customs-feedback-box p {
	margin: 0;
	font-size: 13px;
	line-height: 1.6;
	color: #333;
}

/* 3. 테이블 스타일 */
.essential-table {
	width: 100%;
	border-collapse: collapse;
	margin: 15px 0 30px 0;
	border-top: 2px solid #0f4c81;
}

.essential-table th {
	background-color: #fcfcfc;
	color: #333;
	font-weight: 600;
	padding: 15px;
	border: 1px solid #e1e4e8;
	text-align: left;
	width: 250px;
	font-size: 13px;
}

.essential-table td {
	vertical-align: middle !important;
	padding: 10px 20px !important;
	background-color: #fff;
	border: 1px solid #e1e4e8;
}

.file-slot-active {
	background-color: #f8fbff !important;
}

.file-list-table {
	width: 100%;
	border-collapse: collapse;
	margin-top: 10px;
}

.file-list-table th {
	background: #f8f9fa;
	color: #333;
	padding: 12px;
	border: 1px solid #ddd;
	font-size: 13px;
	font-weight: 600;
}

.file-list-table td {
	padding: 10px;
	border: 1px solid #ddd;
	text-align: center;
	font-size: 13px;
	vertical-align: middle;
}

.section-subtitle {
	font-size: 15px;
	color: #0f4c81;
	font-weight: 700;
	display: flex;
	align-items: center;
	gap: 8px;
	margin-top: 20px;
	margin-bottom: 10px;
}

.section-subtitle::before {
	content: '';
	display: inline-block;
	width: 4px;
	height: 16px;
	background: #0f4c81;
	border-radius: 2px;
}

/* 4. 뱃지 스타일 (15개 상태 대응) */
.badge {
	padding: 3px 10px;
	border-radius: 12px;
	color: #fff;
	font-size: 11px;
	display: inline-block;
	min-width: 60px;
	text-align: center;
	font-weight: 500;
}

.badge.wait {
	background: #6c757d;
} /* 회색: 대기/입고 */
.badge.ing {
	background: #0d6efd;
} /* 파랑: 심사중 */
.badge.inspect {
	background: #17a2b8;
} /* 청록: 현품검사 */
.badge.supp {
	background: #fd7e14;
} /* 주황: 보완/정정 */
.badge.pay {
	background: #6f42c1;
} /* 보라: 수리/납부대기/반출승인 등 */
.badge.done {
	background: #28a745;
} /* 초록: 최종완료 */
.badge.err {
	background: #dc3545;
} /* 빨강: 반려/차단 */

/* 5. 파일 링크 및 버튼 */
.file-link {
	text-decoration: none;
	color: #0f4c81;
	font-weight: 600;
	font-size: 14px;
	display: inline-block;
	max-width: 400px;
	white-space: nowrap;
	overflow: hidden;
	text-overflow: ellipsis;
	vertical-align: middle;
}

.file-link:hover {
	text-decoration: underline;
}

.file-view-group {
	margin-bottom: 30px;
}

.file-name-display {
	display: inline-flex;
	align-items: center;
	font-size: 13px;
	color: #666;
}

.btn-file-change {
	padding: 5px 10px;
	background: #0f4c81;
	color: #fff;
	border: none;
	border-radius: 3px;
	cursor: pointer;
	font-size: 12px;
	margin-left: 10px;
	display: none;
}

.btn-file-change:hover {
	background: #09345a;
}

.new-file-badge {
	display: inline-block;
	background-color: #28a745;
	color: white;
	font-size: 11px;
	padding: 2px 6px;
	border-radius: 10px;
	margin-right: 5px;
	vertical-align: middle;
}

.pending-file-text {
	color: #28a745;
	font-weight: bold;
	font-size: 13px;
}

/* 6. 로그 및 폼 */
.log-table {
	width: 100%;
	border-top: 2px solid #666;
	border-collapse: collapse;
	margin-top: 10px;
}

.log-table th {
	background: #f8f9fa;
	padding: 12px;
	border-bottom: 1px solid #ccc;
	font-size: 13px;
	color: #333;
	font-weight: 600;
	text-align: center;
}

.log-table td {
	padding: 12px;
	border-bottom: 1px solid #eee;
	font-size: 13px;
	color: #555;
	text-align: center;
}

.log-table td.text-left {
	text-align: left;
}

.form-table input:not([readonly]), .form-table select:not([disabled]),
	.form-table textarea:not([readonly]) {
	pointer-events: auto !important;
	position: relative !important;
	z-index: 10 !important;
	cursor: text !important;
}

.field-error {
	border: 2px solid #dc3545 !important;
	background-color: #fff !important;
	box-shadow: 0 0 5px rgba(220, 53, 69, 0.3);
}

.scrollable-content {
	overflow-y: auto;
	max-height: 800px;
}

.th-content {
	display: flex;
	justify-content: space-between;
	align-items: center;
	width: 100%;
}

/* 조회/환율조회 버튼 (슬림 네이비) */
.btn-lookup {
    display: inline-flex !important;
    align-items: center !important;
    justify-content: center !important;
    height: 26px !important;
    padding: 0 10px !important;
    background: #4a5568 !important;
    color: #fff !important;
    border: none !important;
    border-radius: 4px !important;
    font-size: 11px !important;
    font-weight: 600 !important;
    cursor: pointer !important;
    transition: background-color 0.2s, transform 0.1s !important;
    line-height: 1 !important;
    white-space: nowrap !important;
}
</style>

<div class="main-content">

	<div class="page-breadcrumb">
		<i class="fas fa-home"></i> 홈 > 수입통관 > 수입신고현황 > 상세조회 (사후관리)
	</div>

	<div class="detail-header">
		<h2 class="page-title">
			수입신고서 상세조회 <span id="statusBadge" class="badge wait"
				style="vertical-align: middle; margin-left: 10px;"></span>
		</h2>

		<div class="action-buttons">
			<button class="btn-print" onclick="window.print()">
				<i class="fas fa-print"></i> 인쇄
			</button>
			<button class="btn-secondary" onclick="history.back()">목록</button>

			<button id="btnSubmitAction" class="btn-primary"
				style="display: none;" onclick="handleFinalSubmit()">
				<i class="fas fa-check-circle"></i> <span id="btnSubmitText">내역
					제출</span>
			</button>

			<button id="btnPayTax" class="btn-primary"
				style="display: none; background-color: #6f42c1;"
				onclick="goToPaymentPage()">
				<i class="fas fa-credit-card"></i> 관세 납부하기
			</button>
		</div>
	</div>

	<div class="decl-info-box">
		<div class="decl-info-item">
			<span class="decl-info-label"><i class="fas fa-file-alt"></i>
				수입신고번호:</span> <span class="decl-info-value" id="declNoDisplay">-</span>
		</div>
		<div class="decl-info-item">
			<span class="decl-info-label"><i class="fas fa-calendar-alt"></i>
				신고일자:</span> <span class="decl-info-value" id="declDateDisplay">-</span>
		</div>
	</div>

	<div class="scrollable-content">

		<div id="customsFeedbackArea" class="customs-feedback-box">
			<h4>
				<i class="fas fa-exclamation-triangle"></i> <span id="feedbackTitle">세관
					요구사항</span>
			</h4>
			<p id="feedbackContent">내용이 여기에 표시됩니다.</p>
		</div>

		<div class="status-tabs">
			<div class="tab-btn active" onclick="switchTab('tab1', this)">1.
				공통사항</div>
			<div class="tab-btn" onclick="switchTab('tab2', this)">2. 결제 및
				세액</div>
			<div class="tab-btn" onclick="switchTab('tab3', this)">3. 란(물품)
				정보</div>
			<div class="tab-btn" onclick="switchTab('tab4', this)">4. 첨부파일</div>
			<div class="tab-btn" onclick="switchTab('tab5', this)">5.
				처리이력(로그)</div>
		</div>

		<div id="tab1" class="tab-pane active"><jsp:include
				page="/WEB-INF/views/client/ims/imswrite/importCommon.jsp" /></div>
		<div id="tab2" class="tab-pane"><jsp:include
				page="/WEB-INF/views/client/ims/imswrite/importPayment.jsp" /></div>
		<div id="tab3" class="tab-pane"><jsp:include
				page="/WEB-INF/views/client/ims/imswrite/importItemDetails.jsp" /></div>

		<div id="tab4" class="tab-pane">
			<div class="file-view-group">
				<span class="section-subtitle">증빙 서류 관리</span>
				<table class="essential-table">
					<colgroup>
						<col style="width: 35%">
						<col style="width: 65%">
					</colgroup>
					<tr>
						<th>
							<div class="th-content">
								<span>1. 인보이스 (Invoice) <span style="color: red">*</span></span>
								<span id="action-INVOICE"></span>
							</div>
						</th>
						<td id="cell-invoice">
							<div id="view-INVOICE">
								<span class="file-name-display" style="color: #ccc;">등록된
									파일 없음</span>
							</div>
						</td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>2. 패킹리스트 (Packing List) <span style="color: red">*</span></span>
								<span id="action-PACKINGLIST"></span>
							</div>
						</th>
						<td id="cell-packing">
							<div id="view-PACKINGLIST">
								<span class="file-name-display" style="color: #ccc;">등록된
									파일 없음</span>
							</div>
						</td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>3. 선하증권 (B/L) <span style="color: red">*</span></span> <span
									id="action-BL"></span>
							</div>
						</th>
						<td id="cell-bl">
							<div id="view-BL">
								<span class="file-name-display" style="color: #ccc;">등록된
									파일 없음</span>
							</div>
						</td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>4. 기타 첨부파일</span> <span id="action-OTHER"></span>
							</div>
						</th>
						<td id="cell-other">
							<div id="view-OTHER">
								<span class="file-name-display" style="color: #ccc;">등록된
									파일 없음</span>
							</div>
						</td>
					</tr>
				</table>
			</div>
		</div>

		<div id="tab5" class="tab-pane">
			<h4
				style="font-size: 14px; margin: 0 0 15px 0; color: #333; border-left: 3px solid #0f4c81; padding-left: 10px;">수입신고
				진행 이력</h4>
			<table class="log-table">
				<thead>
					<tr>
						<th>일시</th>
						<th>상태</th>
						<th>상세 처리내용</th>
						<th>처리자</th>
						<th>처리부서</th>
					</tr>
				</thead>
				<tbody id="logTableBody"></tbody>
			</table>
		</div>

		<div class="footer-mini">Copyright © 2026 Customs Service
			System. All rights reserved.</div>

	</div>
</div>

<script>
    // [1] 전역 변수 설정
    var g_importData = null;
    var g_pendingFiles = {}; 
    
    var API_URL = '/rest/import';
    var FILE_API_URL = '/rest/file';

    var FIELD_MAPPING = {
        'importerName': 'txtImporterTradeName', 'repName': 'txtTaxpayerName',
        'telNo': 'txtRepTel', 'bizRegNo': 'txtBizRegNo',
        'customsId': 'txtTaxpayerCode', 'address': 'txtAddress',
        'overseasBizName': 'txtOverseasBiz', 'overseasCountry': 'txtOverseasNation',
        'importType': 'selImportType', 'cargoMgmtNo': 'txtCargoManageNo',
        'contNo': 'txtContNo', 'vesselName': 'txtVesselName',
        'vesselNation': 'selVesselNation', 'arrivalEstDate': 'dateArrival',
        'bondedInDate': 'dateCarryIn', 'originCountry': 'txtImportNation',
        'arrivalPort': 'txtArrivalPort', 'blNo': 'txtBLNo',
        'submitDate': 'dateWrite', 'currencyCode': 'txtCurrency',
        'payAmount': 'txtPayAmt', 'invoiceNo': 'txtInvNo',
        'invoiceDate': 'dateInv', 'contractNo': 'txtContractNo',
        'contractDate': 'dateCont', 'poNo': 'txtPoNo',
        'poDate': 'datePo', 'incoterms': 'selIncoterms',
        'totalWeight': 'txtTotalWeight', 'originCertYn': 'selOriginCertYn',
        'freightCurrency': 'selFreightCurr', 'freightAmt': 'txtFreightAmt',
        'insuranceCurrency': 'selInsurCurr', 'insuranceAmt': 'txtInsurAmt',
        'addAmtCurrency': 'selAddCurr', 'addAmt': 'txtAddAmt',
        'totalTaxBase': 'txtTotalTaxable', 'totalDuty': 'txtTotalDuty',
        'totalVat': 'txtTotalVat', 'totalTaxSum': 'txtTotalTaxSum',
        'hsCode': 'txtHsCode', 'taxType': 'selTaxKind',
        'itemNameDeclared': 'txtItemName', 'itemNameTrade': 'txtTradeName',
        'modelName': 'txtModelSpec', 'qty': 'txtQty',
        'qtyUnit': 'txtQtyUnit', 'unitPrice': 'txtUnitPrice',
        'totalAmount': 'txtAmount', 'originCode': 'txtOriginCode',
        'originMarkYn': 'selOriginMarkYN', 'netWeight': 'txtNetWeight',
        'taxBaseAmtItem': 'txtTaxableValueKRW'
    };

    document.addEventListener("DOMContentLoaded", function() {
        initPageLayout();
        var urlParams = new URLSearchParams(window.location.search);
        var importId = urlParams.get('id');
        if (importId) fetchImportDetail(importId);
        else { alert("조회할 데이터 ID가 없습니다."); history.back(); }
    });
    
    // 캐시 복원 시 데이터 재조회
    window.addEventListener('pageshow', function(event) {
        if (event.persisted || (window.performance && window.performance.navigation.type == 2)) {
            var urlParams = new URLSearchParams(window.location.search);
            var importId = urlParams.get('id');
            if (importId) fetchImportDetail(importId);
        }
    });

    // [2] 데이터 로드
    function fetchImportDetail(id) {
        axios.get(API_URL + '/' + id, { params: { memRole: 'UA', t: new Date().getTime() } })
            .then(function(response) {
                g_importData = response.data;
                if (!g_importData) return;

                try {
                    applyPageStatus(g_importData);
                    bindDataToForm(g_importData);
                    
                    document.getElementById('declNoDisplay').innerText = g_importData.importNumber || '-';
                    document.getElementById('declDateDisplay').innerText = g_importData.submitDate || '-';
                    
                    renderAttachments(g_importData.fileList || []);
                    if (g_importData.logs) renderLogs(g_importData.logs);
                    showFeedbackBox(g_importData);
                    if (g_importData.errorFields) highlightErrorFields(g_importData.errorFields);
                } catch (e) {
                    console.error("Rendering Error:", e);
                }
            })
            .catch(function(err) {
                alert("데이터 조회 중 오류가 발생했습니다.");
            });
    }

 	// [3] 데이터 바인딩 수정본 (DB컬럼 EMAIL -> DTO email 매핑 대응)
    function bindDataToForm(data) {
    if (!data) return;

    // 1. 일반 필드 처리
    Object.entries(FIELD_MAPPING).forEach(function(entry) {
        var el = document.getElementById(entry[1]);
        if (el && data[entry[0]]) {
            var val = data[entry[0]];
            // 금액 포맷팅 등
            if (String(val).match(/^\d+$/) && (entry[1].includes('Amt') || entry[1].includes('Price'))) {
                val = Number(val).toLocaleString();
            }
            el.value = val;
        }
    });

    // ============================================================
    // [2. 이메일 강제 주입 (0.5초 딜레이)] 
    // ============================================================
    // DTO에서 이메일 값 찾기 (변수명 다양하게 대응)
    var dbEmail = data.email || data.repEmail || data.taxpayerEmail || ''; 

    if (dbEmail) {
        console.log("① DB 이메일 데이터 확인: " + dbEmail);

        // ★ 핵심: 0.5초(500ms) 기다렸다가 실행 (화면 렌더링 완료 보장)
        setTimeout(function() {
            var idEl = document.getElementById('txtTaxpayerEmailId');
            var domainEl = document.getElementById('txtTaxpayerEmailDomain');
            var selectEl = document.getElementById('selTaxpayerEmailDomain');

            if (idEl) {
                console.log("② 입력칸(ID) 찾음. 값 주입 시작.");
                
                var parts = dbEmail.split('@');
                var emailId = parts[0];
                var emailDomain = parts[1];

                // 1. 값 강제 주입
                idEl.value = emailId;
                if (domainEl) domainEl.value = emailDomain;
                
                // 2. 히든 필드 주입
                var hiddenEl = document.getElementById('hiddenEmail');
                if (hiddenEl) hiddenEl.value = dbEmail;

                // 3. 셀렉트 박스 처리
                if (selectEl && emailDomain) {
                    var isExist = false;
                    for (var i = 0; i < selectEl.options.length; i++) {
                        if (selectEl.options[i].value == emailDomain) {
                            selectEl.selectedIndex = i;
                            isExist = true;
                            break;
                        }
                    }
                    if (!isExist) selectEl.value = "direct";
                }
                
                console.log("③ 이메일 주입 완료: " + idEl.value + "@" + (domainEl ? domainEl.value : ""));
            } else {
                console.error("🚨 [오류] 0.5초 뒤에도 입력칸(txtTaxpayerEmailId)을 못 찾았습니다.");
            }
        }, 10);
    }
}

    // [4] 파일첨부 함수
    function renderAttachments(fileList) {
        var uiMap = {
            'INVOICE':     { viewId: 'cell-invoice', actionId: 'action-INVOICE' },
            'PACKINGLIST': { viewId: 'cell-packing', actionId: 'action-PACKINGLIST' },
            'BL':          { viewId: 'cell-bl',      actionId: 'action-BL' },
            'OTHER':       { viewId: 'cell-other',   actionId: 'action-OTHER' }
        };

        Object.keys(uiMap).forEach(function(type) {
            var target = uiMap[type];
            document.getElementById(target.viewId).innerHTML = '<div id="view-' + type + '"><span style="color:#ccc;">등록된 파일 없음</span></div>';
            document.getElementById(target.actionId).innerHTML = '';
        });

        if (fileList && fileList.length > 0) {
            fileList.sort(function(a, b) { return b.fileId - a.fileId; });
            var processedTypes = {};

            fileList.forEach(function(file) {
                var typeRaw = (file.fileType || '').toUpperCase();
                var typeKey = 'OTHER';
                if (typeRaw.indexOf('INVOICE') > -1) typeKey = 'INVOICE';
                else if (typeRaw.indexOf('PACKING') > -1) typeKey = 'PACKINGLIST';
                else if (typeRaw.indexOf('BL') > -1) typeKey = 'BL';

                if (typeKey !== 'OTHER' && processedTypes[typeKey]) return;
                processedTypes[typeKey] = true;

                var icon = getFileIcon(file.fileName);
                var html = '<div style="display: flex; align-items: center; gap: 10px; padding: 5px 0;">' +
                             '<i class="fas ' + icon.class + '" style="color: ' + icon.color + '; font-size: 18px;"></i>' +
                             '<a href="/download/' + file.fileId + '" class="file-link">' + file.fileName + '</a>' +
                             '</div>';
                var viewDiv = document.getElementById('view-' + typeKey);
                if(viewDiv) viewDiv.innerHTML = html;
            });
        }

        Object.keys(uiMap).forEach(function(type) {
            var target = uiMap[type];
            var actionArea = document.getElementById(target.actionId);
            if(actionArea) {
                actionArea.innerHTML = 
                    '<input type="file" id="input-' + type + '" style="display:none" onchange="stageFileForUpload(\'' + type + '\', this)">' +
                    '<button type="button" class="btn-file-change edit-only-btn" onclick="document.getElementById(\'input-' + type + '\').click()">' +
                    '<i class="fas fa-folder-open"></i> ' + (type === 'OTHER' ? '파일 추가' : '파일 변경') +
                    '</button>';
            }
        });
    }

    function stageFileForUpload(type, input) {
        if (!input.files || input.files.length === 0) return;
        var file = input.files[0];
        if (file.size > 10 * 1024 * 1024) { alert("10MB 이하만 가능합니다."); input.value = ""; return; }
        g_pendingFiles[type] = file;
        var viewDiv = document.getElementById('view-' + type);
        if(viewDiv) {
            viewDiv.innerHTML = '<div style="display: flex; align-items: center; gap: 10px; padding: 5px 0;">' +
                                '<span class="new-file-badge">NEW</span>' +
                                '<span class="pending-file-text">' + file.name + '</span>' +
                                '</div>';
        }
    }

    // [5] 페이지 상태 및 뱃지/버튼 제어 (핵심 수정 부분)
    function applyPageStatus(data) {
        if (!data) return;
        var statusRaw = (data.status || '').toString().toUpperCase().trim();
        
        // 1. 뱃지 업데이트
        updateStatusBadge(data);

        // 2. 버튼 가시성 제어
        var btnSubmit = document.getElementById("btnSubmitAction");
        var btnPay = document.getElementById("btnPayTax");
        var btnPrint = document.querySelector(".btn-print"); // 인쇄버튼(상단)

        // 초기화
        btnSubmit.style.display = "none";
        btnPay.style.display = "none";

        // (1) 보완/정정 상태일 때만 '내역 제출' 버튼 표시
        if (statusRaw === 'SUPPLEMENT' || statusRaw === 'CORRECTION') {
            btnSubmit.style.display = "inline-block";
        }

        // (2) 납부 관련 버튼
        if (statusRaw === 'PAY_WAITING') {
            btnPay.style.display = "inline-block";
            btnPay.innerHTML = '<i class="fas fa-credit-card"></i> 관세 납부하기';
            btnPay.onclick = goToPaymentPage;
        } else if (['PAY_COMPLETED', 'APPROVED', 'RELEASE_APPROVED', 'DELIVERED'].includes(statusRaw)) {
            // 납부완료 이후에는 영수증 보기 등으로 활용 가능 (여기선 예시)
            btnPay.style.display = "inline-block";
            btnPay.innerHTML = '<i class="fas fa-file-invoice-dollar"></i> 납부 내역';
            
         // 3. ⭐ [필수 추가] 클릭 시 해당 신고건의 ID를 가지고 고지서 페이지로 이동
            btnPay.onclick = function() {
                var importId = g_importData.importId; // 현재 조회 중인 데이터의 ID
                location.href = '/client/pay/payment/payment?importId=' + importId;
            };
        }

        // (3) 폼 편집 가능 여부
        var isEditable = (statusRaw === 'SUPPLEMENT' || statusRaw === 'CORRECTION');
        toggleFormEditable(isEditable);
    }

    // ★ 상태 코드 정규화 함수 (15개 상태)
    function normalizeStatusString(s) {
        var map = {
            'BONDED_IN': '보세입고완료',
            'WAITING': '심사대기',
            'PHYSICAL': '현품검사중',
            'INSPECTION_COMPLETED': '현품검사완료',
            'SUPPLEMENT': '보완/정정',
            'REVIEWING': '심사중',
            'ACCEPTED': '수리',
            'REJECTED': '반려',
            'PAY_WAITING': '납부 대기',
            'PAY_COMPLETED': '납부 완료',
            'WH_IN_APPROVED': '반입승인',
            'WH_IN_REJECTED': '반입차단',
            'RELEASE_APPROVED': '반출승인',
            'RELEASE_REJECTED': '반출차단',
            'APPROVED': '통관승인',
            'DELIVERED': '출고 완료'
        };
        return map[s] || s;
    }

    // ★ 뱃지 스타일 적용 함수
    function updateStatusBadge(data) {
    var badge = document.getElementById("statusBadge");
    if (!badge || !data) return;
    var s = (data.status || '').toUpperCase().trim();
    var normalized = normalizeStatusString(s);
    
    var cls = 'wait'; // 기본값

    // 리스트 페이지와 동일한 그룹화 로직 적용
    if (['REVIEWING', 'PHYSICAL', 'SUPPLEMENT'].indexOf(s) > -1) {
        cls = 'ing'; // 이제 현품검사중과 보완/정정도 파란색으로 나옵니다.
    } 
    else if (['ACCEPTED', 'PAY_WAITING', 'WH_IN_APPROVED', 'RELEASE_APPROVED'].indexOf(s) > -1) {
        cls = 'pay';
    } 
    else if (['PAY_COMPLETED', 'APPROVED', 'DELIVERED', 'INSPECTION_COMPLETED'].includes(s)) {
        cls = 'done';
    } 
    else if (['REJECTED', 'WH_IN_REJECTED', 'RELEASE_REJECTED'].includes(s)) {
        cls = 'err';
    }
    
    badge.innerText = normalized;
    badge.className = 'badge ' + cls;
}

    // [6] 최종 제출
    async function handleFinalSubmit() {
        if (!confirm('수정된 내용과 파일을 제출하시겠습니까?')) return;
        var btn = document.getElementById("btnSubmitAction");
        btn.disabled = true; btn.innerText = "제출 중...";

        try {
            var formValues = collectFormToData();
            var submissionData = Object.assign({}, g_importData, formValues, { status: 'REVIEWING' });
            
            delete submissionData.fileList;
            delete submissionData.logs;
            delete submissionData.aiDocCheck;

            var formData = new FormData();
            formData.append("data", new Blob([JSON.stringify(submissionData)], { type: 'application/json' }));
            if (g_pendingFiles['INVOICE']) formData.append('invoiceFile', g_pendingFiles['INVOICE']);
            if (g_pendingFiles['PACKINGLIST']) formData.append('packinglistFile', g_pendingFiles['PACKINGLIST']);
            if (g_pendingFiles['BL']) formData.append('blFile', g_pendingFiles['BL']);
            if (g_pendingFiles['OTHER']) formData.append('otherFile', g_pendingFiles['OTHER']);

            var res = await axios.put('/rest/import/modify', formData, { headers: { 'Content-Type': 'multipart/form-data' } });
            if (res.status === 200 || res.data > 0) {
                alert("보완/정정 제출이 완료되었습니다.");
                location.href = "/client/ims/status/list";
            } else throw new Error("서버 응답 오류");
        } catch (err) {
            console.error(err);
            alert("제출 오류: " + (err.response?.data?.message || err.message));
            btn.disabled = false; btn.innerText = "내역 제출";
        }
    }

    // 유틸
    function collectFormToData() {
        var data = {};
        Object.entries(FIELD_MAPPING).forEach(function(entry) {
            var el = document.getElementById(entry[1]);
            if (el) data[entry[0]] = el.value.replace(/,/g, '');
        });
        return data;
    }

    function getFileIcon(fileName) {
        var ext = (fileName || '').split('.').pop().toLowerCase();
        if (['jpg','png','gif','jpeg'].includes(ext)) return { class: 'fa-file-image', color: '#e67e22' };
        if (ext === 'pdf') return { class: 'fa-file-pdf', color: '#e74c3c' };
        if (['xls','xlsx'].includes(ext)) return { class: 'fa-file-excel', color: '#27ae60' };
        return { class: 'fa-file-alt', color: '#666' };
    }

    function toggleFormEditable(isEditable) {
        var inputs = document.querySelectorAll('.form-table input, .form-table select, .form-table textarea');
        inputs.forEach(function(el) {
            if (isEditable) {
                el.removeAttribute('readonly'); if (el.tagName === 'SELECT') el.removeAttribute('disabled');
                el.style.backgroundColor = "#fff";
            } else {
                el.setAttribute('readonly', true); if (el.tagName === 'SELECT') el.setAttribute('disabled', true);
                el.style.backgroundColor = "#f8f9fa";
            }
        });
        document.querySelectorAll('.edit-only-btn').forEach(function(btn) {
            btn.style.display = isEditable ? 'inline-block' : 'none';
        });
    }

    function renderLogs(logs) {
        var tbody = document.getElementById('logTableBody');
        if(!tbody) return;
        tbody.innerHTML = (logs && logs.length) ? '' : '<tr><td colspan="5" style="padding:30px; color:#999; text-align:center;">이력이 없습니다.</td></tr>';
        if(logs && logs.length) {
            logs.forEach(function(log) {
                var normalized = normalizeStatusString(log.status); 
                // 로그 테이블 내 뱃지 스타일도 동일하게 적용
                var cls = 'wait';
                var s = (log.status||'').toUpperCase();
                if (s === 'REVIEWING') cls = 'ing';
                else if (s === 'PHYSICAL') cls = 'inspect';
                else if (s === 'SUPPLEMENT') cls = 'supp';
                else if (['ACCEPTED','PAY_WAITING','WH_IN_APPROVED','RELEASE_APPROVED'].includes(s)) cls = 'pay';
                else if (['PAY_COMPLETED','APPROVED','DELIVERED'].includes(s)) cls = 'done';
                else if (['REJECTED','WH_IN_REJECTED','RELEASE_REJECTED'].includes(s)) cls = 'err';

                var tr = document.createElement('tr');
                tr.innerHTML = '<td>' + (log.regDate || '-') + '</td>' +
                               '<td><span class="badge ' + cls + '">' + normalized + '</span></td>' +
                               '<td class="text-left">' + (log.content || '-') + '</td>' +
                               '<td>' + (log.processorName || '시스템') + '</td>' +
                               '<td>' + (log.deptName || '세관') + '</td>';
                tbody.appendChild(tr);
            });
        }
    }

    function showFeedbackBox(data) {
        var box = document.getElementById('customsFeedbackArea');
        if(!box) return;
        var s = (data.status || '').toUpperCase();
        if ((s === 'SUPPLEMENT' || s === 'REJECTED') && data.aiDocCheck) {
            box.style.display = "block";
            document.getElementById('feedbackContent').innerHTML = data.aiDocCheck.docComment || (data.rejectReason || '내용 없음');
            if (s === 'REJECTED') box.classList.add('error');
            else box.classList.remove('error');
        } else {
            box.style.display = "none";
        }
    }

    function highlightErrorFields(list) {
        document.querySelectorAll('.field-error').forEach(function(el) { el.classList.remove('field-error'); });
        if(Array.isArray(list)) {
            list.forEach(function(key) { 
                var id = FIELD_MAPPING[key]; 
                var el = document.getElementById(id);
                if(el) el.classList.add('field-error'); 
            });
        }
    }

    function switchTab(id, el) {
        document.querySelectorAll('.tab-pane').forEach(function(p) { p.classList.remove('active'); });
        document.querySelectorAll('.tab-btn').forEach(function(b) { b.classList.remove('active'); });
        document.getElementById(id).classList.add('active'); 
        if(el) el.classList.add('active');
    }
    
    function initPageLayout() { document.querySelectorAll('.form-section').forEach(function(s) { s.style.display = 'block'; }); }
    function goToPaymentPage() { if (g_importData) location.href = '/client/pay/payment/payment?importId=' + g_importData.importId; }
</script>