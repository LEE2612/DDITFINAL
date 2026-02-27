<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<style>
/* 1. 탭 메뉴 스타일 */
.status-tabs { display: flex; gap: 0; margin: 20px 0 0 0; border-bottom: 3px solid #0f4c81; background: transparent; padding: 0; flex-shrink: 0; }
.status-tabs .tab-btn { flex: 1; padding: 14px 20px; background: #f8f9fa; border: none; border-bottom: 3px solid transparent; cursor: pointer; font-weight: 600; font-size: 14px; color: #666; transition: all 0.3s ease; position: relative; margin-bottom: -3px; border-radius: 0; }
.status-tabs .tab-btn:first-child { border-top-left-radius: 8px; }
.status-tabs .tab-btn:last-child { border-top-right-radius: 8px; }
.status-tabs .tab-btn:hover { background: rgba(15, 76, 129, 0.08); color: #0f4c81; }
.status-tabs .tab-btn.active { background: #fff; color: #0f4c81; border-bottom-color: #0f4c81; font-weight: bold; box-shadow: 0 -2px 8px rgba(0, 0, 0, 0.05); }

/* 2. 그리드 컨테이너 */
.ag-grid-container { width: 100%; height: auto !important; min-height: 600px; overflow-y: auto; -ms-overflow-style: none; scrollbar-width: none; padding: 30px; padding-bottom: 20px; background: #fff; box-sizing: border-box; display: flex; flex-direction: column; }
.ag-grid-container::-webkit-scrollbar { display: none; }

.page-header { margin-bottom: 10px; padding-bottom: 15px; border-bottom: 2px solid #e0e0e0; flex-shrink: 0; }
.page-title { font-size: 22px; font-weight: bold; color: #0f4c81; margin-bottom: 8px; }
.breadcrumb-text { font-size: 12px; color: #888; }

/* 3. 검색창 스타일 */
[id$="_searchBox"] { display: flex; align-items: center; gap: 10px; padding: 15px 20px; background: #f8f9fa; border: 1px solid #ddd; border-radius: 4px; margin-bottom: 15px; flex-wrap: wrap; flex-shrink: 0; }
[id$="_searchBox"] input, [id$="_searchBox"] select { height: 34px; padding: 0 10px; border: 1px solid #ccc; border-radius: 4px; font-size: 13px; }
[id$="_searchBox"] button { height: 34px; padding: 0 15px; font-weight: bold; }

/* 4. 그리드 본체 */
#exportDeclGrid { width: 100%; height: auto !important; min-height: 480px; flex: none; }
.ag-theme-quartz .ag-row { cursor: pointer; }

/* 5. 뱃지 스타일 */
.badge { padding: 3px 10px; border-radius: 12px; color: #fff; font-size: 11px; display: inline-block; min-width: 60px; text-align: center; font-weight: 500; }
.badge.wait { background: #6c757d; }   /* 심사대기 */
.badge.ing { background: #0d6efd; }    /* 심사중 */
.badge.inspect { background: #17a2b8; } /* 검사중 */
.badge.supp { background: #fd7e14; }   /* 보완/정정 */
.badge.pay { background: #6f42c1; }    /* 수리 (보라색) */
.badge.done { background: #28a745; }   /* 승인 */
.badge.err { background: #dc3545; }    /* 반려 */
</style>

<div class="ag-grid-container">
    <div class="page-header">
        <h2 class="page-title">수출신고 현황 조회</h2>
        <div class="breadcrumb-text">
            <i class="fas fa-home"></i> Home > 수출통관 > 수출신고 현황 조회
        </div>
    </div>

    <jsp:include page="/WEB-INF/components/AgGridList.jsp">
        <jsp:param name="gridId" value="exportDeclGrid" />
        <jsp:param name="showSearch" value="true" />
        <jsp:param name="showActions" value="true" />
    </jsp:include>
</div>

<script>
/* Spring Security 세션 정보 가져오기 (수입과 동일하게 추가) */
window.USER_CONTEXT = {
    memId: "${sessionScope.SPRING_SECURITY_CONTEXT.authentication.principal.realUser.memId != null ? sessionScope.SPRING_SECURITY_CONTEXT.authentication.principal.realUser.memId : 0}",
    memRole: "${sessionScope.SPRING_SECURITY_CONTEXT.authentication.principal.realUser.memRole != null ? sessionScope.SPRING_SECURITY_CONTEXT.authentication.principal.realUser.memRole : 'GUEST'}"
};
console.log("🔐 Export List - Session Loaded:", window.USER_CONTEXT);

var myGridApi;
var GRID_ID = 'exportDeclGrid';

//[1] 상태 코드 정규화
function normalizeStatus(status) {
    if (!status) return '-';
    var s = status.toString().toUpperCase().trim();
    
    var statusMap = {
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
        'APPROVED': '통관승인',
        'DELIVERED': '출고 완료'
    };
    
    return statusMap[s] || status;
}

//[2] 뱃지 렌더러
function statusBadgeRenderer(p) {
    var originalStatus = p.value || '';
    var normalizedStatus = normalizeStatus(originalStatus);
    var s = originalStatus.toString().toUpperCase().trim();
    
    var cls = 'wait'; 
    
    if (['REVIEWING', 'PHYSICAL', 'SUPPLEMENT'].includes(s)) cls = 'ing';
    else if (['ACCEPTED', 'PAY_WAITING', 'WH_IN_APPROVED', 'RELEASE_APPROVED'].includes(s)) cls = 'pay';
    else if (['PAY_COMPLETED', 'APPROVED', 'DELIVERED'].includes(s)) cls = 'done';
    else if (['REJECTED', 'WH_IN_REJECTED', 'RELEASE_REJECTED'].includes(s)) cls = 'err';
    
    return '<span class="badge ' + cls + '">' + normalizedStatus + '</span>';
}

// 데이터 로드 함수
function loadPageData(pageNum) {
    if (!myGridApi) return;
    
    var page = pageNum || 1;
    myGridApi.showLoadingOverlay();

    // 동적으로 현재 로그인한 사용자 ID 가져오기
    var currentMemId = (window.USER_CONTEXT && window.USER_CONTEXT.memId) || 0;

    var statusValue = document.getElementById('searchStatus') ? document.getElementById('searchStatus').value : '';
    var searchCondition = document.getElementById('searchCondition') ? document.getElementById('searchCondition').value : '';
    var searchText = document.getElementById('searchText') ? document.getElementById('searchText').value : '';
    var startDate = document.getElementById('startDate') ? document.getElementById('startDate').value : '';
    var endDate = document.getElementById('endDate') ? document.getElementById('endDate').value : '';

    var params = { 
        memId: parseInt(currentMemId), // ★수정: 80 -> 동적 ID
        pageNum: page,
        amount: 10,
        status: (statusValue === 'ALL') ? '' : statusValue,
        type: searchCondition,
        keyword: searchText,
        startDate: startDate,
        endDate: endDate
    };

    axios.get('/rest/export', { params: params })
        .then(function(response) {
            var rowData = response.data;
            var totalCount = 0;
            var totalPages = 0;

            if (rowData && rowData.length > 0) {
                totalCount = rowData[0].totalCount || 0;
                totalPages = rowData[0].totalPage || 1;
            }
            
            if (typeof myGridApi.setGridOption === 'function') {
                myGridApi.setGridOption('rowData', rowData);
            } else {
                myGridApi.setRowData(rowData);
            }
            
            var totalEl = document.getElementById(GRID_ID + '_totalCount');
            if (totalEl) totalEl.innerText = totalCount.toLocaleString();

            renderCustomPagination(page, totalPages);
            myGridApi.hideOverlay();
            if (!rowData || rowData.length === 0) myGridApi.showNoRowsOverlay();
        })
        .catch(function(err) {
            console.error("❌ 데이터 로드 실패:", err);
            myGridApi.hideOverlay();
        });
}

function renderCustomPagination(currentPage, totalPages) {
    var paginationArea = document.getElementById(GRID_ID + '_pagination');
    if (!paginationArea) return;
    if (totalPages <= 0) { paginationArea.innerHTML = ''; return; }

    var html = '';
    var isFirst = (currentPage === 1);
    var isLast = (currentPage === totalPages);
    
    html += '<button class="pg-btn" onclick="loadPageData(1)" ' + (isFirst ? 'disabled' : '') + '><i class="fas fa-angle-double-left"></i></button>';
    html += '<button class="pg-btn" onclick="loadPageData(' + (currentPage - 1) + ')" ' + (isFirst ? 'disabled' : '') + '><i class="fas fa-angle-left"></i></button>';
    
    var start = Math.max(1, currentPage - 2);
    var end = Math.min(totalPages, start + 4);
    if (end - start < 4) start = Math.max(1, end - 4);

    for (var i = start; i <= end; i++) {
        var activeClass = (i === currentPage) ? 'active' : '';
        html += '<button class="pg-btn ' + activeClass + '" onclick="loadPageData(' + i + ')">' + i + '</button>';
    }

    html += '<button class="pg-btn" onclick="loadPageData(' + (currentPage + 1) + ')" ' + (isLast ? 'disabled' : '') + '><i class="fas fa-angle-right"></i></button>';
    html += '<button class="pg-btn" onclick="loadPageData(' + totalPages + ')" ' + (isLast ? 'disabled' : '') + '><i class="fas fa-angle-double-right"></i></button>';
    
    paginationArea.innerHTML = html;
}

document.addEventListener('DOMContentLoaded', function() {
    var columnDefs = [
        { headerName: "No", field: "rnum", width: 70, cellClass: "ag-center-cell" }, 
        { headerName: "수출신고번호", field: "exportNumber", width: 180, cellClass: "cell-left" }, 
        { headerName: "신고일자", field: "submitDate", width: 110 },
        { headerName: "진행상태", field: "status", width: 120, cellRenderer: statusBadgeRenderer },
        { headerName: "물품명", field: "itemNameDeclared", flex: 1, cellClass: "cell-left" },
        { headerName: "목적국", field: "destCountry", width: 90 }, 
        { 
            headerName: "신고금액(KRW)", field: "totalDeclAmt", width: 140, cellClass: "cell-right",
            valueFormatter: function(p) { return p.value ? Math.round(p.value).toLocaleString() : '0'; }
        }
    ];

    var searchFields = [
        { type: 'dateRange', label: '신고일자', startId: 'startDate', endId: 'endDate', field: 'submitDate' }, 
        { 
            type: 'select', label: '진행상태', id: 'searchStatus', width: '120px', 
            options: [
                { value: '', label: '전체상태' },
                { value: 'BONDED_IN', label: '보세입고완료' },
                { value: 'WAITING', label: '심사대기' },
                { value: 'REVIEWING', label: '심사중' },
                { value: 'PHYSICAL', label: '현품검사중' },
                { value: 'SUPPLEMENT', label: '보완/정정' },
                { value: 'ACCEPTED', label: '수리' },
                { value: 'REJECTED', label: '반려' },
                { value: 'PAY_WAITING', label: '납부 대기' },
                { value: 'PAY_COMPLETED', label: '납부 완료' },
                { value: 'WH_IN_APPROVED', label: '반입승인' },
                { value: 'WH_IN_REJECTED', label: '반입차단' },
                { value: 'RELEASE_APPROVED', label: '반출승인' },
                { value: 'RELEASE_REJECTED', label: '반출차단' },
                { value: 'APPROVED', label: '통관승인' },
                { value: 'DELIVERED', label: '출고 완료' }
            ]
        },
        { 
            type: 'select', label: '검색조건', id: 'searchCondition', width: '120px', 
            options: [
                { value: 'exportNumber', label: '신고번호' },
                { value: 'itemNameDeclared', label: '물품명' },
                { value: 'destCountry', label: '목적국' }
            ] 
        },
        { type: 'text', label: '', id: 'searchText', width: '250px', placeholder: '검색어를 입력하세요' }
    ];
    
    initAgGrid(GRID_ID, {
        columnDefs: columnDefs,
        rowData: [], 
        pageSize: 10,
        searchFields: searchFields,
        serverSide: true,
        actionButtons: [
            { label: '수출 신고', icon: 'fas fa-plus', onClick: "location.href='/client/exp/expwrite/exportBase'", primary: true }
        ],
        onRowClicked: function(e) {
            if (e.data && e.data.exportId) {
                location.href = '/client/exp/status/detail?id=' + e.data.exportId;
            }
        }
    });

    window[GRID_ID + '_customSearch'] = loadPageData;

    setTimeout(function() {
        var gridElement = document.getElementById(GRID_ID);
        myGridApi = window[GRID_ID + '_api'] || (gridElement ? gridElement.gridApi : null);

        if (myGridApi) {
            console.log("✅ 수출 Grid API 연결 완료");
            
            // ★ 수정됨: 대시보드 파라미터(searchDate) 처리 로직 추가
            var urlParams = new URLSearchParams(window.location.search);
            
            // 1. 상태값 처리
            var status = urlParams.get('status');
            if (status) { 
                var st = document.getElementById('searchStatus'); 
                if(st) st.value = status; 
            }

            // 2. 날짜값 처리 (searchDate가 있으면 이걸 우선 사용)
            var searchDate = urlParams.get('searchDate');
            if (searchDate) {
                var sd = document.getElementById('startDate');
                var ed = document.getElementById('endDate');
                if(sd) sd.value = searchDate;
                if(ed) ed.value = searchDate;
            } else {
                // searchDate가 없으면 기존 방식(startDate, endDate) 확인
                var sDate = urlParams.get('startDate');
                var eDate = urlParams.get('endDate');
                if (sDate) { var sd = document.getElementById('startDate'); if(sd) sd.value = sDate; }
                if (eDate) { var ed = document.getElementById('endDate'); if(ed) ed.value = eDate; }
            }

            // 데이터 로드
            loadPageData(1);
        }
    }, 200);
});
</script>