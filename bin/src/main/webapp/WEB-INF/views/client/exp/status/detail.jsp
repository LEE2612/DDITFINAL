<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<link rel="stylesheet"
	href="/css/shipper/ims/importreport/importstatusdetail.css">

<style>
/* 1. 레이아웃 및 탭 */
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

/* 2. 첨부파일 및 기타 스타일 */
.file-view-group {
	margin-bottom: 30px;
}

.file-group-title {
	font-size: 14px;
	font-weight: bold;
	color: #333;
	margin-bottom: 10px;
	border-left: 3px solid #0f4c81;
	padding-left: 10px;
}

.btn-file-del {
	color: #dc3545;
	background: none;
	border: none;
	font-weight: bold;
	cursor: pointer;
	padding: 5px 10px;
	margin-left: 10px;
	font-size: 14px;
}

.btn-file-del:hover {
	background-color: #ffe6e6;
	border-radius: 4px;
}

/* 3. 상태 피드백 박스 & 에러 */
.customs-feedback-box {
	animation: fadeIn 0.4s ease-out;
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

.field-error {
	border: 2px solid #dc3545 !important;
	background-color: #fff !important;
	box-shadow: 0 0 5px rgba(220, 53, 69, 0.3);
}

/* 4. 로그 테이블 */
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

/* 5. 폼 제어 */
.form-table input:not([readonly]), .form-table select:not([disabled]),
	.form-table textarea:not([readonly]) {
	pointer-events: auto !important;
	position: relative !important;
	z-index: 10 !important;
	cursor: text !important;
}

/* 6. 헤더 정보 박스 */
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

/* 7. 뱃지 스타일 (보라색 pay 추가) */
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
} /* 파랑: 심사/검사 */
.badge.inspect {
	background: #17a2b8;
} /* 청록: (사용안함, ing로 통합가능) */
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

/* 필수 증빙 서류 테이블 디자인 */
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
	display: table-cell;
	vertical-align: middle;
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

/* 파일 테이블 */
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
}

/* 섹션 소제목 */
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

/* 파일 링크 */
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

/* 헤더 */
.detail-header {
	display: flex;
	justify-content: space-between;
	align-items: center;
	padding: 10px 0;
	margin-bottom: 15px;
	border-bottom: 1px solid #eee;
}

.title-area {
	display: flex;
	align-items: center;
}

.action-buttons {
	display: flex;
	gap: 8px;
	flex-wrap: nowrap;
}

.action-buttons button {
	display: flex;
	align-items: center;
	gap: 5px;
	padding: 8px 15px;
	font-size: 13px;
	font-weight: 600;
	white-space: nowrap;
	cursor: pointer;
	border-radius: 4px;
}

#btnPrintCertificate {
	color: white;
	border: none;
}

/* 버튼 및 배지 UI 추가 */
.th-content {
	display: flex;
	justify-content: space-between;
	align-items: center;
	width: 100%;
}

.btn-file-change {
	padding: 4px 8px;
	background: #0f4c81;
	color: #fff;
	border: none;
	border-radius: 3px;
	cursor: pointer;
	font-size: 11px;
	white-space: nowrap;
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
</style>

<div class="main-content">

	<div class="page-breadcrumb">
		<i class="fas fa-home"></i> 홈 > 수출통관 > 수출신고현황 > 상세조회
	</div>

	<div class="detail-header">
		<div class="title-area">
			<h2 class="page-title">
				수출신고서 상세조회 <span id="statusBadge" class="badge wait"
					style="vertical-align: middle; margin-left: 10px;"></span>
			</h2>
		</div>

		<div class="action-buttons">
			<button id="btnPrintCertificate" class="btn-print"
				style="display: none; background-color: #007bff;"
				onclick="printExportCertificate()">
				<i class="fas fa-file-invoice"></i> 수출신고필증
			</button>

			<button id="btnReleaseAction" class="btn-primary"
				style="display: none; background-color: #6f42c1; border-color: #6f42c1;"
				onclick="handleRelease()">
				<i class="fas fa-truck-moving"></i> 물품 반출신고
			</button>

			<button id="btnSubmitAction" class="btn-primary"
				style="display: none;" onclick="handleFinalSubmit()">
				<i class="fas fa-check-circle"></i> <span id="btnSubmitText">내역
					제출</span>
			</button>

			<button class="btn-print" onclick="window.print()">
				<i class="fas fa-print"></i> 인쇄
			</button>
			<button class="btn-secondary" onclick="history.back()">목록</button>
		</div>
	</div>

	<div class="decl-info-box">
		<div class="decl-info-item">
			<span class="decl-info-label"><i class="fas fa-file-alt"></i>
				수출신고번호:</span> <span class="decl-info-value" id="declNoDisplay">-</span>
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
				공통사항1</div>
			<div class="tab-btn" onclick="switchTab('tab2', this)">2. 공통사항2</div>
			<div class="tab-btn" onclick="switchTab('tab3', this)">3. 물품정보</div>
			<div class="tab-btn" onclick="switchTab('tab4', this)">4. 첨부파일</div>
			<div class="tab-btn" onclick="switchTab('tab5', this)">5. 처리이력</div>
		</div>

		<div id="tab1" class="tab-pane active">
			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportCommon.jsp" />
		</div>
		<div id="tab2" class="tab-pane">
			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportCommon2.jsp" />
		</div>
		<div id="tab3" class="tab-pane">
			<jsp:include
				page="/WEB-INF/views/client/exp/expwrite/exportItemDetails.jsp" />
		</div>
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
						<td id="cell-invoice"><span class="file-name-display"
							style="color: #ccc;">등록된 파일 없음</span></td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>2. 패킹리스트 (Packing List) <span style="color: red">*</span></span>
								<span id="action-PACKINGLIST"></span>
							</div>
						</th>
						<td id="cell-packing"><span class="file-name-display"
							style="color: #ccc;">등록된 파일 없음</span></td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>3. 선하증권 (B/L) <span style="color: red">*</span></span> <span
									id="action-BL"></span>
							</div>
						</th>
						<td id="cell-bl"><span class="file-name-display"
							style="color: #ccc;">등록된 파일 없음</span></td>
					</tr>
					<tr>
						<th>
							<div class="th-content">
								<span>4. 기타 첨부파일</span> <span id="action-OTHER"></span>
							</div>
						</th>
						<td id="cell-other"><span class="file-name-display"
							style="color: #ccc;">등록된 파일 없음</span></td>
					</tr>
				</table>
			</div>
		</div>

		<div id="tab5" class="tab-pane">
			<h4
				style="font-size: 14px; margin: 0 0 15px 0; color: #333; border-left: 3px solid #0f4c81; padding-left: 10px;">수출신고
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
				<tbody id="logTableBody">
				</tbody>
			</table>
		</div>

		<div class="footer-mini">Copyright © 2026 Customs Service
			System. All rights reserved.</div>

	</div>
</div>

<script>
    // [1] 전역 변수 설정
    let g_exportData = null;
    let g_pendingFiles = {};      // 변경된 필수 파일 대기열
    let g_pendingOtherFiles = []; // 추가된 기타 파일 대기열
    
    const API_URL = '/rest/export';
    const FILE_API_URL = '/rest/file';

    const FIELD_MAPPING = {
        exporterName: 'txtExporterName',      repName: 'txtExporterRep',
        bizRegNo: 'txtBizRegNo',             buyerIdNo: 'txtExporterIdNo',
        customsId: 'txtExporterCustomsCode',  buyerName: 'txtBuyerName',
        buyerAddress: 'txtBuyerCode',        dclType: 'selDclType',
        transMode: 'selTransMode',           exportKind: 'selExportKind',
        paymentMethod: 'selPaymentMethod',    incoterms: 'selIncoterms',
        destCountry: 'txtDestCountry',       loadingPort: 'txtLoadPort',
        transportMode: 'selTransportMode',    containerMode: 'selContainerMode',
        goodsLoc: 'txtGoodsLoc',             goodsType: 'selGoodsType',
        refundApplicant: 'selRefundApplicant',
        exchangeRate: 'txtExchangeRate',      currencyCode: 'selCurrencyCode',
        payAmount: 'txtPaymentAmount',       freightAmt: 'txtFreightKRW',
        insuranceAmt: 'txtInsuranceKRW',     cargoMgmtNo: 'txtCargoMgmtNo',
        bondedRepName: 'txtBondedReporter',   carrierName: 'txtCarrierCode',
        vesselName: 'txtVesselName',         loadingLoc: 'txtLoadBondedArea',
        contNo: 'txtContNo',
        invoiceNo: 'txtInvoiceNo',           hsCode: 'txtHsCode',
        itemNameDeclared: 'txtGoodsDesc',     itemNameTrade: 'txtTradeName',
        brandName: 'txtBrandName',           modelName: 'txtModelSpec',
        qty: 'txtQty',                       qtyUnit: 'selQtyUnit',
        unitPrice: 'txtUnitPrice',           totalDeclAmt: 'txtAmount',
        totalWeight: 'txtNetWeight',         totalPackCnt: 'txtPackageQty',
        originCountry: 'txtOriginCountry',    originCriteria: 'selOriginCriteria',
        originMarkYn: 'selOriginMarkYn',     originCertType: 'selOriginCertType',
        invoiceSign: 'selInvoiceSign',       attachYn: 'txtAttachYn'
    };

    document.addEventListener("DOMContentLoaded", function() {
        initPageLayout();
        const urlParams = new URLSearchParams(window.location.search);
        const exportId = urlParams.get('id');

        if (exportId) {
            fetchExportDetail(exportId);
        } else {
            alert("조회할 데이터 ID가 없습니다.");
            history.back();
        }
    });

    // [2] 데이터 상세 정보 호출
    function fetchExportDetail(id) {
        axios.get(`\${API_URL}/\${id}`, { params: { memRole: 'UA' } })
            .then(response => {
                g_exportData = response.data;
                if (!g_exportData) { alert("데이터가 존재하지 않습니다."); return; }

                bindDataToForm(g_exportData);
                renderContainerList(g_exportData.containerList);

                document.getElementById('declNoDisplay').innerText = g_exportData.exportNumber || '-';
                document.getElementById('declDateDisplay').innerText = g_exportData.submitDate || '-';

                renderAttachments(g_exportData.fileList || []);
                applyPageStatus(g_exportData);
                
                if (g_exportData.logs) renderLogs(g_exportData.logs);
                showFeedbackBox(g_exportData);

                if (g_exportData.errorFields && g_exportData.errorFields.length > 0) {
                    highlightErrorFields(g_exportData.errorFields);
                }
            })
            .catch(error => {
                console.error("❌ 상세 정보 로드 실패:", error);
                alert("데이터 조회 중 오류가 발생했습니다.");
            });
    }

 // [3] 첨부파일 렌더링 (기타 첨부파일 1:1 방식 적용)
    function renderAttachments(fileList) {
        // 매핑 정보 확장 (OTHER 추가)
        const uiMap = {
            'INVOICE':     { viewId: 'cell-invoice', actionId: 'action-INVOICE' },
            'PACKINGLIST': { viewId: 'cell-packing', actionId: 'action-PACKINGLIST' },
            'BL':          { viewId: 'cell-bl',      actionId: 'action-BL' },
            'OTHER':       { viewId: 'cell-other',   actionId: 'action-OTHER' }
        };

        // 초기화
        Object.keys(uiMap).forEach(type => {
            const target = uiMap[type];
            const viewCell = document.getElementById(target.viewId);
            const actionSpan = document.getElementById(target.actionId);

            if(viewCell) {
                viewCell.innerHTML = `<div id="view-\${type}"><span class="file-name-display" style="color:#ccc;">등록된 파일 없음</span></div>`;
                viewCell.closest('td').classList.remove('file-slot-active');
            }
            if(actionSpan) actionSpan.innerHTML = '';
        });

        // 파일 목록 순회
        if (fileList && fileList.length > 0) {
            fileList.forEach(file => {
                let typeRaw = (file.fileType || '').toUpperCase().replace(/[\s_-]/g, '');
                let typeKey = 'OTHER'; // 기본값은 OTHER

                if (typeRaw === 'INVOICE') typeKey = 'INVOICE';
                else if (typeRaw.includes('PACKING') || typeRaw === 'PL') typeKey = 'PACKINGLIST';
                else if (typeRaw === 'BL') typeKey = 'BL';

                const fileName = file.fileName || '';
                const ext = fileName.split('.').pop().toLowerCase();
                const iconData = getFileIcon(fileName); // 기존 아이콘 함수 활용

                const fileLinkHtml = `
                    <div style="display: flex; align-items: center; gap: 10px; padding: 5px 0;">
                        <i class="fas \${iconData.class}" style="color: \${iconData.color}; font-size: 18px;"></i>
                        <a href="/download/\${file.fileId}" class="file-link" title="\${fileName}">\${fileName}</a>
                    </div>
                `;

                // 해당 슬롯에 파일 표시
                if (uiMap[typeKey]) {
                    const target = uiMap[typeKey];
                    const viewCell = document.getElementById(target.viewId);
                    const viewDiv = viewCell.querySelector(`#view-\${typeKey}`);
                    if(viewDiv) viewDiv.innerHTML = fileLinkHtml;
                    viewCell.closest('td').classList.add('file-slot-active');
                }
            });
        }

        // 모든 슬롯(필수+기타)에 [파일 변경] 버튼 주입
        Object.keys(uiMap).forEach(type => {
            const target = uiMap[type];
            const actionSpan = document.getElementById(target.actionId);
            if (actionSpan) {
                const accept = ".pdf,.jpg,.jpeg,.png,.xlsx,.xls";
                actionSpan.innerHTML = `
                    <input type="file" id="input-\${type}" style="display:none" accept="\${accept}" onchange="stageFileForUpload('\${type}', this)">
                    <button type="button" class="btn-file-change edit-only-btn" onclick="document.getElementById('input-\${type}').click()">
                        <i class="fas fa-folder-open"></i> \${type === 'OTHER' ? '파일 추가' : '파일 변경'}
                    </button>
                `;
            }
        });
    }

 // [4] 파일 선택 핸들러 (통합)
    function stageFileForUpload(type, input) {
        if (!input.files || input.files.length === 0) return;
        const file = input.files[0];
        
        if (file.size > 10 * 1024 * 1024) {
            alert("파일 크기는 10MB를 초과할 수 없습니다.");
            input.value = "";
            return;
        }

        // 대기열에 저장
        g_pendingFiles[type] = file;

        // UI 업데이트 (NEW 배지 표시)
        const viewIdMap = { 'INVOICE': 'cell-invoice', 'PACKINGLIST': 'cell-packing', 'BL': 'cell-bl', 'OTHER': 'cell-other' };
        const viewCell = document.getElementById(viewIdMap[type]);
        
        if(viewCell) {
            const viewDiv = viewCell.querySelector(`#view-\${type}`);
            viewDiv.innerHTML = `
                <div style="display: flex; align-items: center; gap: 10px; padding: 5px 0;">
                    <span class="new-file-badge">NEW</span>
                    <span class="pending-file-text">\${file.name}</span>
                    <span style="font-size:11px; color:#666;">(제출 시 업로드)</span>
                </div>
            `;
            viewCell.closest('td').classList.add('file-slot-active');
        }
    }

    function stageOtherFile(input) {
         if (!input.files || input.files.length === 0) return;
         const file = input.files[0];
         g_pendingOtherFiles.push(file);
         
         const tbody = document.getElementById('fileTableBody');
         const emptyRow = document.getElementById('emptyFileRow');
         if(emptyRow) emptyRow.remove();
         
         const tr = document.createElement('tr');
         tr.style.backgroundColor = "#e8f4ff";
         tr.innerHTML = `
            <td><span class="new-file-badge">NEW</span></td>
            <td>\${file.name.split('.').pop().toUpperCase()}</td>
            <td style="text-align: left; padding-left: 20px;"><span class="pending-file-text">\${file.name}</span></td>
            <td>-</td>
            <td><button type="button" class="btn-file-del" onclick="removePendingOther(this, '\${file.name}')"><i class="fas fa-trash-alt"></i></button></td>
         `;
         tbody.appendChild(tr);
         input.value = "";
    }
    
    function removePendingOther(btn, fileName) {
        g_pendingOtherFiles = g_pendingOtherFiles.filter(f => f.name !== fileName);
        btn.closest('tr').remove();
        const tbody = document.getElementById('fileTableBody');
        if(tbody.children.length === 0) {
             tbody.innerHTML = '<tr id="emptyFileRow"><td colspan="5" style="padding: 30px; color: #999; text-align:center;">등록된 기타 첨부파일이 없습니다.</td></tr>';
        }
    }

    // [5] 상태 제어
    function applyPageStatus(data) {
        if (!data) return;
        const statusRaw = (data.status || '').toString().toUpperCase().trim();
        
        updateStatusBadge(data);

        const btnPrint = document.getElementById("btnPrintCertificate");
        const btnRelease = document.getElementById("btnReleaseAction");
        const btnSubmit = document.getElementById("btnSubmitAction");

        if(btnPrint) btnPrint.style.display = "none";
        if(btnRelease) btnRelease.style.display = "none";
        if(btnSubmit) btnSubmit.style.display = "none";

        if (statusRaw === 'ACCEPTED') {
            if(btnPrint) btnPrint.style.display = "inline-block";
            if(btnRelease) btnRelease.style.display = "inline-block";
        } 
        else if (statusRaw === 'SUPPLEMENT' || statusRaw === 'CORRECTION') {
            if(btnSubmit) {
                btnSubmit.style.display = "inline-block";
                btnSubmit.innerHTML = '<i class="fas fa-check-circle"></i> 보완/정정 내역 제출';
            }
        } 
        else if (['APPROVED', 'RELEASE_APPROVED', 'PAY_COMPLETED'].includes(statusRaw)) {
            if(btnPrint) btnPrint.style.display = "inline-block";
        }

        toggleFormEditable(statusRaw === 'SUPPLEMENT' || statusRaw === 'CORRECTION');
    }

 	// [6] 최종 제출 (보완/정정)
    async function handleFinalSubmit() {
        if (!confirm('수정된 내용과 변경된 파일을 제출하시겠습니까?')) return;

        const btnSubmit = document.getElementById("btnSubmitAction");
        btnSubmit.disabled = true;
        btnSubmit.innerText = "제출 중...";

        try {
            const formValues = collectFormToData(); // 기존 함수 사용
            const submissionData = {
                ...g_exportData,
                ...formValues,
                status: 'REVIEWING',
                docComment: '보완/정정 자료 제출 완료 (파일 수정 포함)'
            };
            
            // 서버 에러 방지용 삭제 로직
            delete submissionData.fileList;
            delete submissionData.containerList;
            delete submissionData.logs;
            delete submissionData.aiDocCheck;

            const formData = new FormData();
            formData.append("data", new Blob([JSON.stringify(submissionData)], { type: 'application/json' }));

            // 파일 추가 (컨트롤러 RequestPart 이름에 맞춤)
            if (g_pendingFiles['INVOICE']) formData.append('invoiceFile', g_pendingFiles['INVOICE']);
            if (g_pendingFiles['PACKINGLIST']) formData.append('packinglistFile', g_pendingFiles['PACKINGLIST']);
            if (g_pendingFiles['BL']) formData.append('blFile', g_pendingFiles['BL']);
            if (g_pendingFiles['OTHER']) formData.append('otherFile', g_pendingFiles['OTHER']); // ★ 기타 파일 추가

            const res = await axios.put('/rest/export/modify', formData, {
                headers: { 'Content-Type': 'multipart/form-data' }
            });

            if (res.status === 200 || res.data > 0) {
                alert("성공적으로 제출되었습니다.");
                location.href = "/client/exp/status/list";
            } else {
                throw new Error("서버 응답 오류");
            }

        } catch (err) {
            console.error("제출 오류:", err);
            alert("제출 중 오류가 발생했습니다: " + (err.response?.data?.message || err.message));
            btnSubmit.disabled = false;
            btnSubmit.innerText = "내역 제출";
        }
    }

    function collectFormToData() {
         const updateData = {};
         Object.entries(FIELD_MAPPING).forEach(([dtoKey, htmlId]) => {
             const el = document.getElementById(htmlId);
             if (el) {
                 let val = el.value.trim();
                 const isNumeric = /Amt|Amount|Price|Qty|Weight|Rate|Cnt/i.test(dtoKey);
                 if (isNumeric) val = val.replace(/,/g, '');
                 updateData[dtoKey] = val;
             }
         });
         return updateData;
    }

    function toggleFormEditable(isEditable) {
        const inputs = document.querySelectorAll('.form-table input, .form-table select, .form-table textarea');
        inputs.forEach(el => {
            if (isEditable) {
                el.removeAttribute('readonly'); el.removeAttribute('disabled');
                el.style.backgroundColor = "#fff";
                el.style.border = "1px solid #ced4da";
            } else {
                el.setAttribute('readonly', true);
                if (el.tagName === 'SELECT') el.setAttribute('disabled', true);
                el.style.backgroundColor = "#f8f9fa";
                el.style.border = "1px solid #e9ecef";
            }
        });

        const editButtons = document.querySelectorAll('.edit-only-btn');
        editButtons.forEach(btn => {
            btn.style.display = isEditable ? 'inline-block' : 'none';
        });
    }

    function renderContainerList(list) {
        const tbody = document.getElementById('containerListBody');
        if (!tbody || !Array.isArray(list)) return;
        tbody.innerHTML = '';
        const isEditable = (g_exportData && (g_exportData.status === 'SUPPLEMENT' || g_exportData.status === 'CORRECTION'));
        list.forEach((item) => {
            if (typeof ContainerManager !== 'undefined') {
                ContainerManager.addRow();
                const rows = tbody.querySelectorAll('tr');
                const lastRow = rows[rows.length - 1];
                const input = lastRow.querySelector('input[name="containerNumbers"]');
                if (input) {
                    input.value = item.containerNo || '';
                    if (!isEditable) {
                        input.readOnly = true;
                        input.style.backgroundColor = "#f8f9fa";
                    }
                }
            }
        });
    }

    function bindDataToForm(data) {
        if (!data) return;
        Object.entries(FIELD_MAPPING).forEach(([dtoKey, htmlId]) => {
            const el = document.getElementById(htmlId);
            if (!el) return;
            let val = data[dtoKey] ?? '';
            if (val !== '' && !isNaN(val)) {
                const isNumeric = /Amt|Amount|Price|Qty|Weight|Rate|Cnt/i.test(dtoKey);
                if (isNumeric) val = Number(val).toLocaleString(undefined, { maximumFractionDigits: 2 });
            }
            el.value = val;
        });
    }

    function updateStatusBadge(data) {
        const badge = document.getElementById("statusBadge");
        if (!badge || !data) return;
        const s = (data.status || '').toUpperCase().trim();
        const normalized = normalizeStatusString(s);
        
        let cls = 'wait'; // 기본 회색 (BONDED_IN, WAITING)

        // 파란색 (진행중)
        if (['REVIEWING', 'PHYSICAL'].includes(s)) cls = 'ing';
        // 주황색 (조치필요)
        else if (s === 'SUPPLEMENT') cls = 'supp';
        // 보라색 (중간 승인/대기)
        else if (['ACCEPTED', 'PAY_WAITING', 'WH_IN_APPROVED', 'RELEASE_APPROVED'].includes(s)) cls = 'pay';
        // 초록색 (최종 완료/승인)
        else if (['PAY_COMPLETED', 'APPROVED', 'DELIVERED'].includes(s)) cls = 'done';
        // 빨간색 (에러/반려)
        else if (['REJECTED', 'WH_IN_REJECTED', 'RELEASE_REJECTED'].includes(s)) cls = 'err';
        
        badge.innerText = normalized;
        badge.className = `badge \${cls}`;
    }

    function normalizeStatusString(s) {
        const map = {
            'BONDED_IN': '보세입고완료',
            'WAITING': '심사대기',
            'PHYSICAL': '현품검사중',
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
            'APPROVED': '통관승인'
        };
        return map[s] || s;
    }

    function showFeedbackBox(data) {
        if (!data) return;
        const aiCheck = data.aiDocCheck;
        const statusRaw = (data.status || '').toString().toUpperCase().trim(); 
        const feedbackBox = document.getElementById('customsFeedbackArea');
        const feedbackTitle = document.getElementById('feedbackTitle');
        const feedbackContent = document.getElementById('feedbackContent');

        if (!feedbackBox) return;

        if ((statusRaw === 'SUPPLEMENT' || statusRaw === 'CORRECTION')) {
            feedbackBox.style.display = "block";
            if (aiCheck && aiCheck.riskScore >= 80) feedbackBox.classList.add('error');
            else feedbackBox.classList.remove('error');
            feedbackTitle.innerText = "세관 보완 요구사항";
            let detail = '확인된 보완 요구사항 내용이 없습니다.';
            if (aiCheck && aiCheck.docComment) detail = aiCheck.docComment;
            else if (data.rejectReason) detail = data.rejectReason; 
            feedbackContent.innerHTML = detail;
        } else if (statusRaw === 'REJECTED') {
            feedbackBox.style.display = "block";
            feedbackBox.classList.add('error');
            feedbackTitle.innerText = "세관 반려 사유";
            feedbackContent.innerText = data.rejectReason || "반려 사유가 입력되지 않았습니다.";
        } else {
            feedbackBox.style.display = "none";
        }
    }

    function highlightErrorFields(errorList) {
        document.querySelectorAll('.field-error').forEach(el => el.classList.remove('field-error'));
        if (!errorList || !Array.isArray(errorList)) return;
        errorList.forEach(fieldKey => {
            const elementId = FIELD_MAPPING[fieldKey];
            if (elementId) {
                const el = document.getElementById(elementId);
                if (el) el.classList.add('field-error');
            }
        });
    }

    function renderLogs(logs) {
        const tbody = document.getElementById('logTableBody');
        if (!tbody) return;
        tbody.innerHTML = '';
        if (!logs || logs.length === 0) {
            tbody.innerHTML = '<tr><td colspan="5" style="padding: 20px; color: #999;">처리 이력이 없습니다.</td></tr>';
            return;
        }
        logs.forEach(log => {
            tbody.innerHTML += `<tr><td>\${log.regDate || '-'}</td><td>\${log.status || '-'}</td><td class="text-left">\${log.content || '-'}</td><td>\${log.processor || '시스템'}</td><td>\${log.dept || '-'}</td></tr>`;
        });
    }

    function switchTab(tabId, el) {
        document.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));
        document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
        document.getElementById(tabId).classList.add('active');
        el.classList.add('active');
    }
    
    function initPageLayout() { document.querySelectorAll('.form-section').forEach(s => s.style.display = 'block'); }
    
    document.addEventListener('input', function(e) {
        if (e.target.id === 'txtQty' || e.target.id === 'txtUnitPrice') {
            const qty = parseFloat(document.getElementById('txtQty').value.replace(/,/g, '')) || 0;
            const price = parseFloat(document.getElementById('txtUnitPrice').value.replace(/,/g, '')) || 0;
            const total = (qty * price).toFixed(2);
            const amountEl = document.getElementById('txtAmount');
            if(amountEl) amountEl.value = total;
        }
    });
    
 	// [확장자별 아이콘 매핑 함수]
    function getFileIcon(fileName) {
        const ext = (fileName || '').split('.').pop().toLowerCase();
        let icon = { class: 'fa-file-alt', color: '#666' }; // 기본 아이콘

        switch (ext) {
            case 'pdf': 
                icon = { class: 'fa-file-pdf', color: '#e74c3c' }; break;
            case 'xlsx': case 'xls': case 'csv': 
                icon = { class: 'fa-file-excel', color: '#27ae60' }; break;
            case 'doc': case 'docx': 
                icon = { class: 'fa-file-word', color: '#2980b9' }; break;
            case 'png': case 'jpg': case 'jpeg': case 'gif': 
                icon = { class: 'fa-file-image', color: '#e67e22' }; break;
            case 'zip': case '7z': 
                icon = { class: 'fa-file-archive', color: '#8e44ad' }; break;
        }
        return icon;
    }
    
    // 필증 출력 등 기타 버튼 함수 (필요시 구현)
    function printExportCertificate() { alert("수출신고필증 출력 기능을 준비 중입니다."); }
    function handleRelease() { alert("반출신고 기능을 준비 중입니다."); }
</script>