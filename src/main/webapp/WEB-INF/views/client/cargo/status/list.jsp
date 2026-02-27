<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<style>
/* ===== 공통 스타일 ===== */
.ag-grid-container {
	width: 100%;
	height: auto !important;
	min-height: 700px;
	padding: 30px;
	padding-bottom: 20px;
	background: #fff;
	box-sizing: border-box;
	display: flex;
	flex-direction: column;
}

.page-header {
	margin-bottom: 20px;
	padding-bottom: 15px;
	border-bottom: 2px solid #e0e0e0;
	display: flex;
	justify-content: space-between;
	align-items: center;
}

.page-title {
	font-size: 22px;
	font-weight: bold;
	color: #0f4c81;
	margin: 0;
}

.breadcrumb-text {
	font-size: 12px;
	color: #888;
}

/* ===== 화물 유형 토글 (4종) ===== */
.toggle-group {
	display: inline-flex;
	background-color: #f3f4f6;
	padding: 4px;
	border-radius: 8px;
	gap: 2px;
}

.toggle-btn {
	padding: 8px 18px;
	border: none;
	border-radius: 6px;
	font-size: 13px;
	font-weight: 600;
	cursor: pointer;
	background: transparent;
	color: #6b7280;
	transition: all 0.2s;
	white-space: nowrap;
}

.toggle-btn.active {
	background-color: #0f4c81;
	color: #fff;
	box-shadow: 0 1px 2px rgba(0, 0, 0, 0.1);
}

/* ===== 검색 바 ===== */
.search-bar {
	display: flex;
	align-items: center;
	flex-wrap: wrap;
	gap: 8px;
	padding: 12px 16px;
	background: #f8f9fa;
	border-top: 2px solid #0f4c81;
	border-bottom: 1px solid #ddd;
	margin-bottom: 16px;
}

.search-label {
	font-weight: 600;
	font-size: 12px;
	color: #374151;
	white-space: nowrap;
}

.search-bar .form-select, .search-bar .form-input {
	height: 30px;
	padding: 0 8px;
	border: 1px solid #d1d5db;
	border-radius: 4px;
	font-size: 12px;
	color: #374151;
	background: #fff;
	box-sizing: border-box;
}

.search-bar .form-select {
	min-width: 100px;
	cursor: pointer;
}

.search-bar .form-input {
	width: 180px;
}

.search-bar input[type="date"].form-input {
	width: 130px;
	font-family: inherit;
}

.search-divider {
	width: 1px;
	height: 20px;
	background: #d1d5db;
	margin: 0 4px;
}

.btn-search {
	height: 30px;
	padding: 0 18px;
	background: #0f4c81;
	color: #fff;
	border: none;
	border-radius: 4px;
	font-size: 12px;
	font-weight: 600;
	cursor: pointer;
	display: inline-flex;
	align-items: center;
	gap: 5px;
	margin-left: auto;
}

.btn-search:hover {
	background: #09345a;
}

.btn-reset {
	height: 30px;
	padding: 0 14px;
	background: #fff;
	color: #6b7280;
	border: 1px solid #d1d5db;
	border-radius: 4px;
	font-size: 12px;
	font-weight: 600;
	cursor: pointer;
}

.btn-reset:hover {
	background: #f3f4f6;
}

/* ===== 통계바 ===== */
.stats-bar {
	display: flex;
	align-items: center;
	gap: 12px;
	font-size: 13px;
	color: #4b5563;
	margin-bottom: 10px;
	padding: 8px 14px;
	background: #f0f7ff;
	border-radius: 6px;
	border-left: 3px solid #0f4c81;
}

.stats-value {
	font-weight: 700;
	color: #0f4c81;
}

/* ===== 뱃지 (Modern Style) ===== */
.badge {
    padding: 4px 10px; 
    border-radius: 6px; 
    color: #fff;
    font-size: 11px; 
    font-weight: 600; 
    display: inline-block;
    min-width: 80px; 
    text-align: center;
    line-height: 1.2;
    box-shadow: 0 1px 2px rgba(0,0,0,0.1); 
    letter-spacing: -0.3px;
}

/* 1. 보관/입고 (Blue/Cyan) */
.badge.bonded-in      { background-color: #3b82f6; } 
.badge.bonded         { background-color: #2563eb; } 
.badge.local-in       { background-color: #06b6d4; } 
.badge.local          { background-color: #0891b2; } 

/* 2. 심사/진행 (Orange/Yellow) */
.badge.waiting        { background-color: #f59e0b; } 
.badge.reviewing      { background-color: #ea580c; } 
.badge.physical       { background-color: #d97706; } 
.badge.supplement     { background-color: #b45309; } 

/* 3. 승인/완료 (Green/Teal) */
.badge.accepted       { background-color: #10b981; } 
.badge.approved       { background-color: #059669; } 
.badge.wh-in-approved { background-color: #34d399; color: #064e3b; } 
.badge.rel-approved   { background-color: #6ee7b7; color: #064e3b; } 
.badge.insp-done      { background-color: #14b8a6; } 

/* 4. 납부 (Purple/Pink) */
.badge.pay-waiting    { background-color: #d946ef; } 
.badge.pay-completed  { background-color: #8b5cf6; } 

/* 5. 반려/거부 (Red) */
.badge.rejected       { background-color: #ef4444; } 
.badge.wh-in-rejected { background-color: #b91c1c; } 
.badge.rel-rejected   { background-color: #991b1b; } 

/* 6. 종료 (Gray) */
.badge.delivered      { background-color: #6b7280; } 
.badge.unknown        { background-color: #9ca3af; } 

/* ===== 페이지네이션 맨 끝 화살표(>>) 아이콘 깨짐/색상 강제 수정 ===== */
[id$="_pagination"] button:last-child,
[id$="_pagination"] button:last-child i {
    color: #666 !important; /* 기본 색상을 진한 회색으로 강제 지정 */
}

[id$="_pagination"] button:last-child:disabled,
[id$="_pagination"] button:last-child:disabled i {
    color: #ccc !important; /* 버튼이 비활성화(끝 페이지 도달) 시 연한 회색 */
}

/* 폰트어썸 아이콘이 깨졌을 경우를 대비해 '>>' 아이콘(\f101) 강제 생성 */
[id$="_pagination"] button:last-child i::before {
    content: "\f101" !important; 
    font-family: "Font Awesome 5 Free" !important;
    font-weight: 900 !important;
}
</style>

<div class="ag-grid-container">

	<div class="page-header">
		<div>
			<h2 class="page-title">화물 진행 현황</h2>
			<div class="breadcrumb-text">
				<i class="fas fa-home"></i> Home &gt; 화물관리 &gt; 화물 진행 현황
			</div>
		</div>
		<div class="toggle-group">
			<button type="button" class="toggle-btn active" id="btn-all"
				onclick="changeCargoType('all')">전체 화물</button>
			<button type="button" class="toggle-btn" id="btn-undecl"
				onclick="changeCargoType('undecl')">미신고 화물</button>
			<button type="button" class="toggle-btn" id="btn-import"
				onclick="changeCargoType('import')">수입 화물</button>
			<button type="button" class="toggle-btn" id="btn-export"
				onclick="changeCargoType('export')">수출 화물</button>
		</div>
	</div>

	<div class="search-bar">
		<span class="search-label">등록일</span> 
        <input type="date" id="s-dateFrom" class="form-input" title="시작일"> 
        <span style="font-size: 12px; color: #6b7280;">~</span> 
        <input type="date" id="s-dateTo" class="form-input" title="종료일">

		<div class="search-divider"></div>

		<span class="search-label">신고 상태</span> 
        <select id="s-status" class="form-select" style="min-width: 130px;">
			<option value="">전체</option>
			<option value="BONDED_IN">보세입고완료</option>
			<option value="BONDED">보세보관중</option>
			<option value="LOCAL_IN">국내창고입고완료</option>
			<option value="LOCAL">국내창고보관중</option>
			<option value="WAITING">심사대기</option>
			<option value="PHYSICAL">현품검사중</option>
			<option value="SUPPLEMENT">보완/정정</option>
			<option value="REVIEWING">심사중</option>
			<option value="ACCEPTED">수리</option>
			<option value="INSPECTION_COMPLETED">현품검사완료</option>
			<option value="REJECTED">반려</option>
			<option value="PAY_WAITING">납부 대기</option>
			<option value="PAY_COMPLETED">납부 완료</option>
			<option value="WH_IN_APPROVED">반입승인</option>
			<option value="WH_IN_REJECTED">반입차단</option>
			<option value="RELEASE_APPROVED">반출승인</option>
			<option value="RELEASE_REJECTED">반출차단</option>
			<option value="APPROVED">통관승인</option>
			<option value="DELIVERED">출고 완료</option>
		</select>

		<div class="search-divider"></div>

		<span class="search-label">검색</span> 
        <select id="s-searchField" class="form-select" style="min-width: 110px;">
			<option value="itemName">품명</option>
			<option value="contNo">컨테이너번호</option>
			<option value="declNo">신고번호</option>
			<option value="warehouseId">창고</option>
			<option value="positionArea">구역</option>
		</select> 
        <input type="text" id="s-keyword" class="form-input" placeholder="검색어 입력" onkeyup="if(event.keyCode===13) doSearch()">

		<button class="btn-reset" onclick="resetSearch()">
			<i class="fas fa-redo-alt"></i> 초기화
		</button>
		<button class="btn-search" onclick="doSearch()">
			<i class="fas fa-search"></i> 검색
		</button>
	</div>

	<div class="stats-bar" id="statsBar">
		<i class="fas fa-layer-group"></i> 총 <span class="stats-value" id="totalCountDisplay">0</span>건
	</div>

	<jsp:include page="/WEB-INF/components/AgGridList.jsp">
		<jsp:param name="gridId" value="cargoTrackingGrid" />
		<jsp:param name="showSearch" value="false" />
		<jsp:param name="showActions" value="false" />
	</jsp:include>
</div>

<script>
// =========================================================
// [1] 전역 변수
// =========================================================
const GRID_ID          = 'cargoTrackingGrid';
let currentCargoType   = 'all';
let originalData       = [];

// =========================================================
// [2] 상태코드 맵
// =========================================================
const STATUS_MAP = {
    'BONDED_IN'            : { label: '보세입고완료',   cls: 'bonded-in' },
    'BONDED'               : { label: '보세보관중',     cls: 'bonded' },
    'LOCAL_IN'             : { label: '국내입고완료',   cls: 'local-in' },
    'LOCAL'                : { label: '국내보관중',     cls: 'local' },
    'WAITING'              : { label: '심사대기',       cls: 'waiting' },
    'REVIEWING'            : { label: '심사중',         cls: 'reviewing' },
    'PHYSICAL'             : { label: '현품검사중',     cls: 'physical' },
    'SUPPLEMENT'           : { label: '보완/정정',      cls: 'supplement' },
    'ACCEPTED'             : { label: '수리',           cls: 'accepted' },
    'INSPECTION_COMPLETED' : { label: '현품검사완료',   cls: 'insp-done' },
    'APPROVED'             : { label: '통관승인',       cls: 'approved' },
    'WH_IN_APPROVED'       : { label: '반입승인',       cls: 'wh-in-approved' },
    'RELEASE_APPROVED'     : { label: '반출승인',       cls: 'rel-approved' },
    'PAY_WAITING'          : { label: '납부 대기',      cls: 'pay-waiting' },
    'PAY_COMPLETED'        : { label: '납부 완료',      cls: 'pay-completed' },
    'REJECTED'             : { label: '반려',           cls: 'rejected' },
    'WH_IN_REJECTED'       : { label: '반입차단',       cls: 'wh-in-rejected' },
    'RELEASE_REJECTED'     : { label: '반출차단',       cls: 'rel-rejected' },
    'DELIVERED'            : { label: '출고 완료',      cls: 'delivered' }
};

// =========================================================
// [3] 헬퍼 함수
// =========================================================
const getGridApi = () => window[GRID_ID + '_api'];

const getCargoType = (item) => {
    if (!item.declNo || item.declNo.trim() === '') return 'undecl';
    const prefix = item.declNo.substring(0, 3).toUpperCase();
    if (prefix === 'IMP') return 'import';
    if (prefix === 'EXP') return 'export';
    return 'undecl';
};

const getStatus = (item) => {
    const type = getCargoType(item);
    if (type === 'import' && item.importMaster && item.importMaster.status) return item.importMaster.status;
    if (type === 'export' && item.exportMaster && item.exportMaster.status) return item.exportMaster.status;
    if (item.importMaster && item.importMaster.status) return item.importMaster.status;
    if (item.exportMaster && item.exportMaster.status) return item.exportMaster.status;
    return item.positionArea || '';
};

const cargoStatusRenderer = (params) => {
    const code = params.value || '';
    const m = STATUS_MAP[code];
    if (m) return '<span class="badge ' + m.cls + '">' + m.label + '</span>';
    return '<span class="badge unknown">' + (code || '-') + '</span>';
};

// =========================================================
// [4] 검색 / 초기화 / 토글
// =========================================================
const changeCargoType = (type) => {
    currentCargoType = type;
    ['all', 'undecl', 'import', 'export'].forEach(t => {
        const btn = document.getElementById('btn-' + t);
        if (btn) btn.className = (t === type) ? 'toggle-btn active' : 'toggle-btn';
    });
    applyFiltersAndRender(false);
};

const doSearch = () => applyFiltersAndRender(false);

const resetSearch = () => {
    document.getElementById('s-dateFrom').value    = '';
    document.getElementById('s-dateTo').value      = '';
    document.getElementById('s-status').value      = '';
    document.getElementById('s-keyword').value     = '';
    document.getElementById('s-searchField').value = 'itemName';
    applyFiltersAndRender(false);
};

//=========================================================
//[5] 필터 적용 및 그리드 업데이트
//=========================================================
const applyFiltersAndRender = (isBackground) => {
 const api = getGridApi();
 if (!api) return;

 const dateFrom    = document.getElementById('s-dateFrom').value;
 const dateTo      = document.getElementById('s-dateTo').value;
 const statusVal   = document.getElementById('s-status').value;
 const keyword     = (document.getElementById('s-keyword').value || '').trim().toLowerCase();
 const searchField = document.getElementById('s-searchField').value;

 const filtered = originalData.filter(item => {
     // 1. 파손된 화물은 목록에서 제외 (정상 화물만 표시)
     if (item.damagedYn === 'Y') return false;
		
     // 2. 화물 유형(수입/수출 등) 필터 (중복 제거됨)
     if (currentCargoType !== 'all' && getCargoType(item) !== currentCargoType) return false;
     
     // 3. 날짜 필터
     if (dateFrom || dateTo) {
         const regDate = (item.regDate || '').substring(0, 10);
         if (dateFrom && regDate < dateFrom) return false;
         if (dateTo   && regDate > dateTo)   return false;
     }

     // 4. 상태 필터
     if (statusVal && getStatus(item) !== statusVal) return false;

     // 5. 키워드 검색
     if (keyword) {
         let target = '';
         if      (searchField === 'itemName')     target = (item.itemName    || '').toLowerCase();
         else if (searchField === 'contNo')       target = (item.contNo      || '').toLowerCase();
         else if (searchField === 'declNo')       target = (item.declNo      || '').toLowerCase();
         else if (searchField === 'warehouseId')  target = (item.warehouseId || '').toLowerCase();
         else if (searchField === 'positionArea') target = (item.positionArea|| '').toLowerCase();
         if (!target.includes(keyword)) return false;
     }
     return true;
 });

 // 그리드 데이터 반영
 if (typeof api.setGridOption === 'function') {
     api.setGridOption('rowData', filtered);
 } else {
     api.setRowData(filtered);
 }

 // 총 건수 표시
 const el = document.getElementById('totalCountDisplay');
 if (el) el.innerText = filtered.length.toLocaleString();

 if (!isBackground) {
     api.hideOverlay();
     if (filtered.length === 0) api.showNoRowsOverlay();
 }
};

// =========================================================
// [6] 데이터 로드
// =========================================================
const loadPageData = (isBackground) => {
    const api = getGridApi();
    
    console.log("1. 현재 찾은 그리드 API:", api); // 로그 추가
    
    if (!api) { 
        console.log("2. 그리드 준비 안됨! 0.1초 뒤 재시도..."); // 로그 추가
        setTimeout(() => loadPageData(isBackground), 100); 
        return; 
    }
    
    console.log("3. 그리드 준비 완료! Axios 요청 시작합니다."); // 로그 추가
    
    if (!isBackground) api.showLoadingOverlay();

    axios.get('/rest/warehouse/list')
        .then(res => {
            originalData = res.data || [];
            applyFiltersAndRender(isBackground);
        })
        .catch(err => {
            console.error('데이터 로드 실패:', err);
            if (!isBackground) api.hideOverlay();
        });
};

// =========================================================
// [7] SSE 수신 함수
// =========================================================
function fetchSilentData() {
    console.log("🔔 [SSE] 신호 감지 -> 화물 백그라운드 갱신 시도");
    loadPageData(true);
}

// =========================================================
// [8] 초기화
// =========================================================
document.addEventListener('DOMContentLoaded', () => {

    const colDefs = [
        { headerName: '컨테이너 번호', field: 'contNo', width: 180, pinned: 'left', cellClass: 'cell-left' },
        { headerName: '신고 상태', width: 145, cellRenderer: cargoStatusRenderer, valueGetter: p => getStatus(p.data) },
        { headerName: '신고번호', field: 'declNo', width: 195 },
        { headerName: '창고', field: 'warehouseId', width: 120, valueGetter: p => p.data.warehouseId || '-' },
        { headerName: '구역', field: 'positionArea', width: 110, valueGetter: p => {
                const v = p.data.positionArea || '';
                if (v === 'BONDED') return '보세구역';
                if (v === 'LOCAL')  return '국내구역';
                return v || '-';
        }},
        { headerName: '품명', field: 'itemName', flex: 1, minWidth: 180, cellClass: 'cell-left' },
        { headerName: '화주', width: 150, valueGetter: p => {
                const type = getCargoType(p.data);
                if (type === 'import') return (p.data.importMaster && p.data.importMaster.importerName) || p.data.repName || '-';
                if (type === 'export') return (p.data.exportMaster && p.data.exportMaster.exporterName) || p.data.repName || '-';
                return p.data.repName || '-';
        }},
        { headerName: '수량/중량', width: 130, valueGetter: p => (p.data.qty || 0) + ' / ' + (p.data.grossWeight || 0) + 'kg' },
        { headerName: '최초등록일시', field: 'regDate', width: 160, valueGetter: p => p.data.regDate || '-' }
    ];

    initAgGrid(GRID_ID, {
        columnDefs: colDefs,
        rowData:    [],
        pageSize:   10,
        onRowClicked: e => {
            if (e.data && e.data.stockId) {
                location.href = '/client/cargo/status/detail?stockNo=' + e.data.stockId;
            }
        }
    });

    loadPageData(false);
 	// 리스트 화면도 수입/수출/창고 3가지 상태 변화를 모두 감지해서 표를 조용히 새로고침합니다!
    if (typeof initGlobalSSE === 'function') {
        initGlobalSSE(["WAREHOUSE_REFRESH", "IMPORT_REFRESH", "EXPORT_REFRESH"], fetchSilentData);
    }
});
</script>