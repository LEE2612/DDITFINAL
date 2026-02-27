<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c"%>

<style>
/* 1. 그리드 컨테이너 */
.ag-grid-container {
    width: 100%;
    height: auto !important;
    min-height: 600px;
    overflow-y: auto;
    -ms-overflow-style: none;
    scrollbar-width: none;
    padding: 30px;
    padding-bottom: 20px;
    background: #fff;
    box-sizing: border-box;
    display: flex;
    flex-direction: column;
}

.ag-grid-container::-webkit-scrollbar { display: none; }

.page-header {
    margin-bottom: 10px;
    padding-bottom: 15px;
    border-bottom: 2px solid #e0e0e0;
    flex-shrink: 0;
}

.page-title {
    font-size: 22px;
    font-weight: bold;
    color: #0f4c81;
    margin-bottom: 8px;
}

.breadcrumb-text { font-size: 12px; color: #888; }

/* 2. 뱃지 스타일 */
.badge { padding: 3px 10px; border-radius: 12px; color: #fff; font-size: 11px; display: inline-block; min-width: 60px; text-align: center; font-weight: 500; }
.badge.wait { background: #6c757d; }
.badge.ing { background: #0d6efd; }
.badge.inspect { background: #17a2b8; }
.badge.supp { background: #fd7e14; }
.badge.pay { background: #6f42c1; }
.badge.done { background: #28a745; }
.badge.err { background: #dc3545; }
</style>

<div class="ag-grid-container">
    <div class="page-header">
        <h2 class="page-title">수입신고 현황 조회</h2>
        <div class="breadcrumb-text">
            <i class="fas fa-home"></i> Home > 수입통관 > 수입신고 현황 조회
        </div>
    </div>

    <jsp:include page="/WEB-INF/components/AgGridList.jsp">
        <jsp:param name="gridId" value="importDeclGrid" />
        <jsp:param name="showSearch" value="true" />
        <jsp:param name="showActions" value="true" />
    </jsp:include>
</div>

<script>
// =========================================================
// [1] JWT 토큰 안전 처리 (화면 렌더링 보장)
// =========================================================
(function() {
    try {
        function parseJwt(token) {
            if (!token) return null;
            var base64Url = token.split('.')[1];
            var base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
            var jsonPayload = decodeURIComponent(window.atob(base64).split('').map(function(c) {
                return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
            }).join(''));
            return JSON.parse(jsonPayload);
        }

        var token = localStorage.getItem('accessToken') || sessionStorage.getItem('accessToken');
        var userInfo = parseJwt(token);
        
        var memId = 0;
        var memRole = 'GUEST';

        if (userInfo) {
            // 토큰 구조에 따라 ID 추출 (Provider 설정에 따라 다를 수 있음)
            if (userInfo.memId) { 
                memId = userInfo.memId; 
                memRole = userInfo.memRole; 
            } else if (userInfo.realUser) { 
                memId = userInfo.realUser.memId; 
                memRole = userInfo.realUser.memRole; 
            }
        }
    } catch (e) {
        console.error("⚠️ 토큰 처리 중 오류:", e);
        window.USER_CONTEXT = { memId: 0, memRole: 'GUEST' };
    }
})();

// =========================================================
// [2] 그리드 및 리스트 로직
// =========================================================
var myGridApi;
var GRID_ID = 'importDeclGrid';
// 전역 변수 할당 (var 사용)
var currentMemId = (window.USER_CONTEXT && window.USER_CONTEXT.memId) || 0;
var currentRole = (window.USER_CONTEXT && window.USER_CONTEXT.memRole) || 'GUEST';

// 상태 코드 변환
function normalizeStatus(status) {
    if (!status) return '-';
    var s = status.toString().toUpperCase().trim();
    var map = {
        'BONDED_IN': '(보세)입고완료', 'WAITING': '심사대기', 'PHYSICAL': '현품검사중',
        'SUPPLEMENT': '보완/정정', 'REVIEWING': '심사중', 'ACCEPTED': '수리', 'INSPECTION_COMPLETED': '현품검사완료',
        'REJECTED': '반려', 'PAY_WAITING': '납부 대기', 'PAY_COMPLETED': '납부 완료',
        'WH_IN_APPROVED': '반입승인', 'WH_IN_REJECTED': '반입차단',
        'RELEASE_APPROVED': '반출승인', 'RELEASE_REJECTED': '반출차단',
        'APPROVED': '통관승인', 'DELIVERED': '출고 완료'
    };
    return map[s] || status;
}

// 뱃지 렌더러
function statusBadgeRenderer(p) {
    var s = (p.value || '').toUpperCase().trim();
    var txt = normalizeStatus(s);
    var cls = 'wait';
    
    if (['REVIEWING','PHYSICAL','SUPPLEMENT'].indexOf(s) > -1) cls = 'ing';
    else if (['ACCEPTED','PAY_WAITING','WH_IN_APPROVED','RELEASE_APPROVED'].indexOf(s) > -1) cls = 'pay';
    else if (['PAY_COMPLETED','APPROVED','DELIVERED','INSPECTION_COMPLETED'].indexOf(s) > -1) cls = 'done';
    else if (['REJECTED','WH_IN_REJECTED','RELEASE_REJECTED'].indexOf(s) > -1) cls = 'err';
    
    return '<span class="badge '+cls+'">'+txt+'</span>';
}

// 데이터 로드
function loadPageData(pageNum) {
    if (!myGridApi) return;
    var page = pageNum || 1;
    myGridApi.showLoadingOverlay();

    var status = document.getElementById('searchStatus') ? document.getElementById('searchStatus').value : '';
    var type = document.getElementById('searchCondition') ? document.getElementById('searchCondition').value : '';
    var keyword = document.getElementById('searchText') ? document.getElementById('searchText').value : '';
    var sDate = document.getElementById('startDate') ? document.getElementById('startDate').value : '';
    var eDate = document.getElementById('endDate') ? document.getElementById('endDate').value : '';

    var params = { 
        memId: parseInt(currentMemId), 
        pageNum: page, 
        amount: 10,
        status: status, 
        type: type, 
        keyword: keyword,
        startDate: sDate, 
        endDate: eDate
    };

    axios.get('/rest/import', { params: params })
        .then(function(res) {
            var data = res.data || [];
            if (myGridApi.setGridOption) myGridApi.setGridOption('rowData', data);
            else myGridApi.setRowData(data);

            var totalCount = (data.length > 0) ? (data[0].totalCount || 0) : 0;
            var totalPages = (data.length > 0) ? (data[0].totalPage || 1) : 1;
            
            var totalEl = document.getElementById(GRID_ID + '_totalCount');
            if(totalEl) totalEl.innerText = totalCount.toLocaleString();

            renderCustomPagination(page, totalPages);
            myGridApi.hideOverlay();
            if (data.length === 0) myGridApi.showNoRowsOverlay();
        })
        .catch(function(err) {
            console.error("데이터 로드 실패:", err);
            myGridApi.hideOverlay();
            myGridApi.showNoRowsOverlay();
        });
}

// [수정됨] 페이징 함수 - JSP 충돌 방지를 위해 문자열 결합(+) 방식 사용
function renderCustomPagination(curr, total) {
    var area = document.getElementById(GRID_ID + '_pagination');
    if (!area) return;
    if (total <= 0) { area.innerHTML = ''; return; }
    
    var h = '';
    var start = Math.max(1, curr - 2);
    var end = Math.min(total, start + 4);
    
    // 이전 버튼
    h += '<button class="pg-btn" onclick="loadPageData(1)" ' + (curr===1 ? 'disabled' : '') + '><i class="fas fa-angle-double-left"></i></button>';
    h += '<button class="pg-btn" onclick="loadPageData(' + (curr-1) + ')" ' + (curr===1 ? 'disabled' : '') + '><i class="fas fa-angle-left"></i></button>';
    
    // 페이지 번호
    for(var i=start; i<=end; i++) {
        var activeClass = (i === curr) ? 'active' : '';
        h += '<button class="pg-btn ' + activeClass + '" onclick="loadPageData(' + i + ')">' + i + '</button>';
    }
    
    // 다음 버튼
    h += '<button class="pg-btn" onclick="loadPageData(' + (curr+1) + ')" ' + (curr===total ? 'disabled' : '') + '><i class="fas fa-angle-right"></i></button>';
    h += '<button class="pg-btn" onclick="loadPageData(' + total + ')" ' + (curr===total ? 'disabled' : '') + '><i class="fas fa-angle-double-right"></i></button>';
    
    area.innerHTML = h;
}

function goToNewDeclaration() { location.href = '/client/ims/imswrite/importBase'; }

document.addEventListener('DOMContentLoaded', function() {
    var colDefs = [
        { headerName: "No", field: "rnum", width: 70, cellClass: "ag-center-cell" }, 
        { headerName: "수입신고번호", field: "importNumber", width: 180, cellClass: "cell-left" }, 
        { headerName: "신고일자", field: "submitDate", width: 110 },
        { headerName: "진행상태", field: "status", width: 120, cellRenderer: statusBadgeRenderer },
        { headerName: "신고품명", field: "itemNameDeclared", flex: 1, cellClass: "cell-left" },
        { headerName: "원산지", field: "originCountry", width: 120 },
        { headerName: "신고가격(원)", field: "totalTaxSum", width: 140, cellClass: "cell-right", valueFormatter: function(p) { return p.value ? Math.round(p.value).toLocaleString() : '0'; } }
    ];

    var searchFields = [
        { type: 'dateRange', label: '신고일자', startId: 'startDate', endId: 'endDate', field: 'submitDate' },
        { type: 'select', label: '진행상태', id: 'searchStatus', width: '140px', options: [
            { value: '', label: '전체' },
            { value: 'WAITING', label: '심사대기' },
            { value: 'REVIEWING', label: '심사중' },
            { value: 'PHYSICAL', label: '현품검사중' },
            { value: 'SUPPLEMENT', label: '보완/정정' },
            { value: 'REJECTED', label: '반려' },
            { value: 'PAY_WAITING', label: '납부 대기' },
            { value: 'PAY_COMPLETED', label: '납부 완료' },
            { value: 'APPROVED', label: '통관승인' },
            { value: 'WH_IN_REJECTED', label: '반입차단' }
        ]},
        { type: 'select', label: '검색조건', id: 'searchCondition', width: '120px', options: [
            { value: 'importNumber', label: '수입신고번호' },
            { value: 'itemNameDeclared', label: '신고품명' },
            { value: 'originCountry', label: '원산지' }
        ]},
        { type: 'text', label: '', id: 'searchText', width: '250px', placeholder: '검색어를 입력하세요' }
    ];
    
    // AG Grid 초기화
    initAgGrid(GRID_ID, {
        columnDefs: colDefs,
        rowData: [], 
        pageSize: 10,
        searchFields: searchFields,
        serverSide: true,
        actionButtons: [{ label: '신규 신고', icon: 'fas fa-plus', onClick: 'goToNewDeclaration()', primary: true }],
        onRowClicked: function(e) { if (e.data.importId) location.href = '/client/ims/status/detail?id=' + e.data.importId; }
    });

    window[GRID_ID + '_customSearch'] = loadPageData;

    // 초기 로딩
    setTimeout(function() {
        var gridEl = document.getElementById(GRID_ID);
        myGridApi = (gridEl && gridEl.gridApi) ? gridEl.gridApi : window[GRID_ID + '_api'];
        
        if (myGridApi) {
            console.log("✅ 그리드 준비 완료");
            
            // 대시보드 파라미터 처리
            var urlParams = new URLSearchParams(window.location.search);
            var status = urlParams.get('status');
            var sDate = urlParams.get('searchDate') || urlParams.get('startDate');
            
            if (status) { var el = document.getElementById('searchStatus'); if(el) el.value = status; }
            if (sDate) { 
                var sEl = document.getElementById('startDate'); 
                var eEl = document.getElementById('endDate');
                if(sEl) sEl.value = sDate; 
                if(eEl) eEl.value = sDate; 
            }

            loadPageData(1);
        }
    }, 200);
});
</script>