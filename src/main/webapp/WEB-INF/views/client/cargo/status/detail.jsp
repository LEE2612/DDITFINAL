<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@ taglib prefix="fn" uri="jakarta.tags.functions"%>

<script src="https://cdn.tailwindcss.com"></script>
<script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>

<style>
.toggle-icon {
	transition: transform 0.2s ease-in-out;
}

.rotate-180 {
	transform: rotate(180deg);
}

/* 전역이 아닌 .cargo-detail-container 내부에만 적용 */
.cargo-detail-container table td, 
.cargo-detail-container table th {
    padding-top: 0.75rem !important;
    padding-bottom: 0.75rem !important;
    font-size: 0.95rem;
}

.custom-scroll::-webkit-scrollbar {
	width: 6px;
}

.custom-scroll::-webkit-scrollbar-track {
	background: #f1f1f1;
}

.custom-scroll::-webkit-scrollbar-thumb {
	background: #d1d5db;
	border-radius: 10px;
}
/* 스켈레톤 UI 스타일 생략 (기존과 동일) */
</style>

<div class="cargo-detail-container w-full bg-gray-50 overflow-y-auto custom-scroll p-6" style="height: calc(100vh - 80px);">
	<div class="space-y-6 max-w-[1600px] mx-auto">

		<div
			class="flex items-center justify-between mb-4 bg-white p-5 rounded-xl shadow-sm border border-gray-200">
			<div class="flex items-center gap-4">
				<button onclick="history.back()"
					class="p-2 hover:bg-gray-100 rounded-full transition-colors">
					<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
						viewBox="0 0 24 24" fill="none" stroke="currentColor"
						stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
						class="text-gray-600">
						<path d="m12 19-7-7 7-7" />
						<path d="M19 12H5" /></svg>
				</button>
				<div>
					<h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">화물
						진행 상세 정보</h1>
					<p class="text-sm text-gray-500 mt-1">
						컨테이너 번호: <span id="hdr-contNo"
							class="font-mono font-bold text-gray-800">-</span>
					</p>
				</div>
			</div>
			<div class="flex items-center gap-3">
				<span id="badge-urgent"
					class="hidden inline-flex items-center px-3 py-1 rounded-md text-xs font-bold uppercase tracking-wider bg-red-100 text-red-800 border border-red-200">긴급
					화물</span> <span id="badge-status"
					class="inline-flex items-center px-3 py-1 rounded-md text-xs font-bold uppercase tracking-wider text-blue-800">-</span>
				<span id="badge-type"
					class="inline-flex items-center px-3 py-1 rounded-md text-xs font-bold uppercase tracking-wider bg-indigo-100 text-indigo-800">-</span>
			</div>
		</div>

		<div class="grid grid-cols-1 md:grid-cols-2 items-start">

			<div
				class="bg-white rounded-xl shadow-md border border-gray-200 overflow-hidden">
				<div
					class="px-6 py-4 border-b border-gray-200 flex justify-between items-center cursor-pointer bg-gray-50/50 hover:bg-gray-50 transition-colors"
					onclick="toggleSection('basicInfo')">
					<h3 class="text-lg font-bold text-gray-800 flex items-center gap-2">기본
						정보</h3>
					<svg id="icon-basicInfo" xmlns="http://www.w3.org/2000/svg"
						width="20" height="20" viewBox="0 0 24 24" fill="none"
						stroke="currentColor" stroke-width="2" stroke-linecap="round"
						stroke-linejoin="round"
						class="text-gray-400 toggle-icon rotate-180">
						<path d="m6 9 6 6 6-6" /></svg>
				</div>
				<div id="basicInfo" class="block">
					<table class="w-full border-collapse">
						<tbody class="divide-y divide-gray-100">
							<tr>
								<th
									class="w-1/3 bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">신고번호</th>
								<td class="px-6 text-gray-900 font-medium" id="d-declNo">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">화주
									명칭</th>
								<td class="px-6 text-gray-900 font-medium" id="d-repName">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">고유번호</th>
								<td class="px-6 text-gray-900 font-medium" id="d-uniqueNo">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">품명</th>
								<td class="px-6 text-gray-900 font-medium" id="d-itemName">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">수량
									/ 중량</th>
								<td class="px-6 text-gray-900 font-medium" id="d-qtyWeight">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">출고
									여부</th>
								<td class="px-6 text-gray-900 font-medium" id="d-delYn">-</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>

			<div
				class="bg-white rounded-xl shadow-md border border-gray-200 overflow-hidden">
				<div
					class="px-6 py-4 border-b border-gray-200 flex justify-between items-center cursor-pointer bg-gray-50/50 hover:bg-gray-50 transition-colors"
					onclick="toggleSection('locationInfo')">
					<h3 class="text-lg font-bold text-gray-800 flex items-center gap-2">위치
						및 시간</h3>
					<svg id="icon-locationInfo" xmlns="http://www.w3.org/2000/svg"
						width="20" height="20" viewBox="0 0 24 24" fill="none"
						stroke="currentColor" stroke-width="2" stroke-linecap="round"
						stroke-linejoin="round"
						class="text-gray-400 toggle-icon rotate-180">
						<path d="m6 9 6 6 6-6" /></svg>
				</div>
				<div id="locationInfo" class="block">
					<table class="w-full border-collapse">
						<tbody class="divide-y divide-gray-100">
							<tr>
								<th
									class="w-1/3 bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">창고
									/ 구역</th>
								<td class="px-6 text-gray-900 font-bold" id="d-location"><span
									class="text-blue-600">-</span></td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">보세/국내
									구분</th>
								<td class="px-6 text-gray-900 font-medium" id="d-positionArea">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">출고일</th>
								<td class="px-6 text-gray-700" id="d-outDate">-</td>
							</tr>
							<tr>
								<th
									class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left">최초
									등록일시</th>
								<td class="px-6 text-gray-700" id="d-regDate">-</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>

			<div
				class="bg-white rounded-xl shadow-md border border-gray-200 overflow-hidden">
				<div
					class="px-6 py-4 border-b border-gray-200 flex justify-between items-center cursor-pointer bg-gray-50/50 hover:bg-gray-50 transition-colors"
					onclick="toggleSection('fileInfo')">
					<h3 class="text-lg font-bold text-gray-800 flex items-center gap-2">첨부파일</h3>
					<svg id="icon-fileInfo" xmlns="http://www.w3.org/2000/svg"
						width="20" height="20" viewBox="0 0 24 24" fill="none"
						stroke="currentColor" stroke-width="2" stroke-linecap="round"
						stroke-linejoin="round"
						class="text-gray-400 toggle-icon rotate-180">
                        <path d="m6 9 6 6 6-6" /></svg>
				</div>
				<div id="fileInfo" class="block p-6">
					<ul id="fileList" class="space-y-2">
						<li class="text-gray-400 text-sm">첨부된 파일이 없습니다.</li>
					</ul>
				</div>
			</div>

			<div
				class="bg-white rounded-xl shadow-md border border-gray-200 overflow-hidden">
				<div
					class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex justify-between items-center cursor-pointer hover:bg-gray-50"
					onclick="toggleSection('masterInfo')">
					<h3 class="text-lg font-bold text-gray-800">통관 마스터 정보</h3>
					<svg id="icon-masterInfo" xmlns="http://www.w3.org/2000/svg"
						width="20" height="20" viewBox="0 0 24 24" fill="none"
						stroke="currentColor" stroke-width="2" stroke-linecap="round"
						stroke-linejoin="round"
						class="text-gray-400 toggle-icon rotate-180">
						<path d="m6 9 6 6 6-6" /></svg>
				</div>
				<div id="masterInfo" class="block">
					<table class="w-full border-collapse">
						<tbody class="divide-y divide-gray-100" id="masterInfoBody">
							<tr>
								<td class="px-6 py-4 text-gray-400 text-center" colspan="2">데이터를
									불러오는 중...</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>

			<div
				class="bg-white rounded-xl shadow-md border border-gray-200 overflow-hidden col-span-1 md:col-span-2">
				<div
					class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex justify-between items-center cursor-pointer hover:bg-gray-50"
					onclick="toggleSection('historyInfo')">
					<h3 class="text-lg font-bold text-gray-800">업무 처리 이력</h3>
					<svg id="icon-historyInfo" xmlns="http://www.w3.org/2000/svg"
						width="20" height="20" viewBox="0 0 24 24" fill="none"
						stroke="currentColor" stroke-width="2" stroke-linecap="round"
						stroke-linejoin="round"
						class="text-gray-400 toggle-icon rotate-180">
						<path d="m6 9 6 6 6-6" /></svg>
				</div>
				<div id="historyInfo"
					class="block overflow-y-auto max-h-[250px] custom-scroll">
					<table class="w-full text-sm">
						<thead class="bg-gray-100 sticky top-0 z-10">
							<tr>
								<th
									class="px-6 py-3 border-b border-gray-200 text-left text-gray-600 font-bold uppercase">처리일시</th>
								<th
									class="px-6 py-3 border-b border-gray-200 text-center text-gray-600 font-bold uppercase">처리유형</th>
								<th
									class="px-6 py-3 border-b border-gray-200 text-right text-gray-600 font-bold uppercase">담당자</th>
							</tr>
						</thead>
						<tbody id="historyBody" class="divide-y divide-gray-100 bg-white">
							<tr>
								<td colspan="3" class="px-6 py-4 text-gray-400 text-center">데이터를
									불러오는 중...</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>

		</div>
	</div>
</div>

<script>
// =========================================================
// 토글
// =========================================================
const toggleSection = (id) => {
    const content = document.getElementById(id);
    const icon    = document.getElementById('icon-' + id);
    content.classList.toggle('hidden');
    icon.classList.toggle('rotate-180');
};

// =========================================================
// URL 파라미터에서 stockNo 추출
// =========================================================
const getStockNo = () => {
    const params = new URLSearchParams(window.location.search);
    return params.get('stockNo');
};

// =========================================================
// 액션 타입 한글 변환
// =========================================================
const ACTION_LABELS = {
    'IMP_RPT' : '수입 입고',
    'LOC_MOD' : '위치 변경',
    'OUTBOUND': '출고 처리',
    'EXP_RPT' : '수출 입고'
};
const actionLabel = (type) => {
    return ACTION_LABELS[type] || type || '-';
};

// =========================================================
// 상태(status) 한글 변환 + 뱃지 CSS 클래스 매핑
// =========================================================
const STATUS_MAP = {
    'BONDED_IN'            : { label: '(보세)입고완료', bg: '#6c757d'                      },
    'WAITING'              : { label: '심사대기',       bg: '#adb5bd', color: '#333'       },
    'PHYSICAL'             : { label: '현품검사중',     bg: '#17a2b8'                      },
    'SUPPLEMENT'           : { label: '보완/정정',      bg: '#fd7e14'                      },
    'REVIEWING'            : { label: '심사중',         bg: '#ffc107', color: '#333'       },
    'ACCEPTED'             : { label: '수리',           bg: '#28a745'                      },
    'INSPECTION_COMPLETED' : { label: '현품검사완료',   bg: '#20c997'                      },
    'REJECTED'             : { label: '반려',           bg: '#dc3545'                      },
    'PAY_WAITING'          : { label: '납부 대기',      bg: '#e83e8c'                      },
    'PAY_COMPLETED'        : { label: '납부 완료',      bg: '#6f42c1'                      },
    'WH_IN_APPROVED'       : { label: '반입승인',       bg: '#5a3d9c'                      },
    'WH_IN_REJECTED'       : { label: '반입차단',       bg: '#b02a37'                      },
    'RELEASE_APPROVED'     : { label: '반출승인',       bg: '#0d6efd'                      },
    'RELEASE_REJECTED'     : { label: '반출차단',       bg: '#dc3545'                      },
    'APPROVED'             : { label: '통관승인',       bg: '#198754'                      },
    'BONDED'               : { label: '보세창고',       bg: '#198754'                      },
    'DELIVERED'            : { label: '출고 완료',      bg: '#6c757d'                      }
};

const statusLabel = (val) => {
    return (STATUS_MAP[val] && STATUS_MAP[val].label) || val || '-';
};

const statusBadgeHtml = (val) => {
    const m = STATUS_MAP[val];
    if (!m) return '<span style="background:#6c757d;color:#fff;padding:3px 10px;border-radius:12px;font-size:11px;display:inline-block;min-width:76px;text-align:center;">' + (val || '-') + '</span>';
    const colorStyle = m.color ? 'color:' + m.color + ';' : 'color:#fff;';
    return '<span style="background:' + m.bg + ';' + colorStyle + 'padding:3px 10px;border-radius:12px;font-size:11px;font-weight:500;display:inline-block;min-width:76px;text-align:center;">' + m.label + '</span>';
};

// =========================================================
// 화물 상세 데이터 렌더링
// =========================================================
const setText = (id, val) => {
    const el = document.getElementById(id);
    if (el) el.textContent = (val !== null && val !== undefined && val !== '') ? val : '-';
};

const renderDetail = (data) => {
    setText('hdr-contNo', data.contNo);

    // 상태 배지
    let status = '';
    if (data.importMaster && data.importMaster.status) status = data.importMaster.status;
    else if (data.exportMaster && data.exportMaster.status) status = data.exportMaster.status;
    else status = data.positionArea;
    document.getElementById('badge-status').innerHTML = statusBadgeHtml(status);

    // 수입/수출 배지
    const isImport = data.importMaster && data.importMaster.importNumber;
    const badgeType = document.getElementById('badge-type');
    if (isImport) {
        badgeType.textContent = '수입';
        badgeType.className = badgeType.className.replace('bg-green-100 text-green-800', '').replace('bg-indigo-100 text-indigo-800', '');
        badgeType.classList.add('bg-indigo-100', 'text-indigo-800');
    } else {
        badgeType.textContent = '수출';
        badgeType.className = badgeType.className.replace('bg-indigo-100 text-indigo-800', '').replace('bg-green-100 text-green-800', '');
        badgeType.classList.add('bg-green-100', 'text-green-800');
    }

    // 기본 정보
    setText('d-declNo',    data.declNo);
    setText('d-repName',   data.repName);
    setText('d-uniqueNo',  data.uniqueNo);
    setText('d-itemName',  data.itemName);
    document.getElementById('d-qtyWeight').textContent = (data.qty || 0) + '개 / ' + (data.grossWeight || 0) + ' kg';
    setText('d-delYn', data.delYn === 'Y' ? '출고완료' : '재고중');

    // 위치 및 시간
    document.getElementById('d-location').innerHTML = '<span class="text-blue-600 font-bold">' + (data.warehouseId || '-') + '</span>';
    setText('d-positionArea', data.positionArea === 'BONDED' ? '보세구역' : (data.positionArea === 'LOCAL' ? '국내구역' : data.positionArea));
    setText('d-outDate',  data.outDate  || '미출고');
    setText('d-regDate', data.regDate || '-');

    // 첨부파일 렌더링
    const fileListEl = document.getElementById('fileList');
    if (data.fileList && data.fileList.length > 0) {
        let fileHtml = '';
        data.fileList.forEach(file => {
            fileHtml += '<li class="flex items-center justify-between p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors">' +
                        '  <div class="flex items-center gap-3 overflow-hidden">' +
                        '    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="text-gray-500 flex-shrink-0"><path d="M14.5 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7.5L14.5 2z"/><polyline points="14 2 14 8 20 8"/></svg>' +
                        '    <span class="text-sm text-gray-700 truncate font-medium">' + file.fileName + '</span>' +
                        '  </div>' +
                        '  <button onclick="downloadFile(\'' + file.fileId + '\')" class="text-blue-600 hover:text-blue-800 text-sm font-semibold flex-shrink-0 flex items-center gap-1">' +
                        '    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" x2="12" y1="15" y2="3"/></svg>' +
                        '    다운로드' +
                        '  </button>' +
                        '</li>';
        });
        fileListEl.innerHTML = fileHtml;
    } else {
        fileListEl.innerHTML = '<li class="text-gray-400 text-sm p-2 text-center">첨부된 파일이 없습니다.</li>';
    }

 	// 통관 마스터 정보
    const masterBody = document.getElementById('masterInfoBody');
    let masterHtml = '';

    // Mapper에 맞춘 파손 여부 및 코멘트 UI 생성 함수
    const getDamageInfoHtml = (damagedYn, damagedComment) => {
        let html = '';
        if (damagedYn === 'Y') {
            html += '<span class="inline-flex items-center px-2.5 py-1 rounded-md text-xs font-bold bg-red-100 text-red-800 border border-red-200">파손 (이상있음)</span>';
            if (damagedComment) {
                html += '<div class="mt-1 text-sm text-red-600 font-medium">사유: ' + damagedComment + '</div>';
            }
        } else if (damagedYn === 'N') {
            html += '<span class="inline-flex items-center px-2.5 py-1 rounded-md text-xs font-bold bg-green-100 text-green-800 border border-green-200">정상</span>';
        } else {
            html += '<span class="inline-flex items-center px-2.5 py-1 rounded-md text-xs font-bold bg-gray-100 text-gray-600 border border-gray-200">확인불가</span>';
        }
        return html;
    };

    if (isImport && data.importMaster) {
        const im = data.importMaster;
        masterHtml += '<tr><th class="w-1/3 bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">수입신고번호</th><td class="px-6 py-3 text-gray-900">' + (im.importNumber || '-') + '</td></tr>';
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">수입자</th><td class="px-6 py-3 text-gray-900">' + (im.importerName || '-') + '</td></tr>';
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">통관 상태</th><td class="px-6 py-3">' + statusBadgeHtml(im.status) + '</td></tr>';
        
        // 수입 파손 여부 (data.damagedYn, data.damagedComment 사용)
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">파손 여부</th><td class="px-6 py-3">' + getDamageInfoHtml(data.damagedYn, data.damagedComment) + '</td></tr>';
        
    } else if (!isImport && data.exportMaster) {
        const em = data.exportMaster;
        masterHtml += '<tr><th class="w-1/3 bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">수출신고번호</th><td class="px-6 py-3 text-gray-900">' + (em.exportNumber || '-') + '</td></tr>';
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">수출자</th><td class="px-6 py-3 text-gray-900">' + (em.exporterName || '-') + '</td></tr>';
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">통관 상태</th><td class="px-6 py-3">' + statusBadgeHtml(em.status) + '</td></tr>';
        
        // 수출 파손 여부 (data.damagedYn, data.damagedComment 사용)
        masterHtml += '<tr><th class="bg-gray-50/50 px-6 font-semibold text-gray-600 text-left py-3">파손 여부</th><td class="px-6 py-3">' + getDamageInfoHtml(data.damagedYn, data.damagedComment) + '</td></tr>';
        
    } else {
        masterHtml = '<tr><td colspan="2" class="px-6 py-4 text-gray-400 text-center">연결된 통관 정보가 없습니다.</td></tr>';
    }
    masterBody.innerHTML = masterHtml;
};

// =========================================================
// 파일 다운로드 함수
// =========================================================
const downloadFile = (fileId) => {
    if(!fileId) {
        alert('파일 ID가 없습니다.');
        return;
    }
    location.href = '/download/' + fileId;
};

// =========================================================
// 처리 이력 렌더링
// =========================================================
const renderHistory = (logs) => {
    const tbody = document.getElementById('historyBody');
    if (!logs || logs.length === 0) {
        tbody.innerHTML = '<tr><td colspan="3" class="px-6 py-4 text-gray-400 text-center">처리 이력이 없습니다.</td></tr>';
        return;
    }
    let html = '';
    logs.forEach(log => {
        html += '<tr class="hover:bg-blue-50/50 transition-colors">'
            + '<td class="px-6 py-4 text-gray-600 font-mono">' + (log.actionDate || '-') + '</td>'
            + '<td class="px-6 py-4 text-center"><span class="bg-white border border-gray-300 px-2 py-1 rounded text-xs">' + actionLabel(log.actionType) + '</span></td>'
            + '<td class="px-3 py-4 text-right text-gray-900 font-semibold">' + (log.workerId || log.memId || '-') + '</td>'
            + '</tr>';
    });
    tbody.innerHTML = html;
};

// =========================================================
// 데이터 로드
// =========================================================
const loadDetail = () => {
    const stockNo = getStockNo();
    
 	// [추가] stockNo가 숫자가 아니면 아예 실행하지 마세요!
    if (!stockNo || isNaN(Number(stockNo))) {
        console.error("잘못된 접근입니다. stockNo가 숫자가 아닙니다:", stockNo);
        return; 
    }

    // 상세 정보
    axios.get('/rest/warehouse/' + stockNo)
        .then(res => {
            if (res.data) renderDetail(res.data);
            else alert('데이터를 찾을 수 없습니다.');
        })
        .catch(err => console.error('상세 조회 실패:', err));

    // 처리 이력
    axios.get('/rest/warehouse/log/' + stockNo)
        .then(res => renderHistory(res.data || []))
        .catch(err => {
            console.warn('이력 조회 실패:', err);
            renderHistory([]);
        });
};

// =========================================================
// 초기화 및 실시간 알림 연결
// =========================================================
document.addEventListener('DOMContentLoaded', () => {
    // 1. 최초 화면 로딩 시 데이터 조회
    loadDetail();

 // 🚨 상세 화면용 코드는 loadDetail()을 호출해야 합니다!
    if (typeof initGlobalSSE === 'function') {
        initGlobalSSE(["WAREHOUSE_REFRESH", "IMPORT_REFRESH", "EXPORT_REFRESH"], () => {
            console.log("🔄 [화물 상세화면] 수입/수출/창고 상태가 변경되어 데이터를 갱신합니다.");
            loadDetail(); // 💡 fetchSilentData가 아니라 이걸 써야 합니다!
        });
    }
});
</script>