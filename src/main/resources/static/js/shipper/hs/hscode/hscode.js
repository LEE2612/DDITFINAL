/**
 * [공통] HS코드 조회 팝업 모듈 (의류 전용 예시)
 */

// 값을 전달받을 input의 ID를 저장하는 변수
let targetInputId = '';

// [수정] 의류 관련 가상의 HS코드 데이터 (10자리 포맷: XXXX.XX.XXXX)
const HS_CODE_DATA = [
    { code: '6109.10.1000', desc: '티셔츠 (면으로 만든 것으로 한정하며, 편물에 한함)' },
    { code: '6109.90.1000', desc: '티셔츠 (재생셀룰로오스 섬유로 만든 것)' },
    { code: '6203.42.0000', desc: '남성용 바지 (면으로 만든 것, 청바지 포함)' },
    { code: '6204.62.0000', desc: '여성용 바지 (면으로 만든 것)' },
    { code: '6115.95.0000', desc: '양말 (면으로 만든 것)' },
    { code: '6201.30.0000', desc: '남성용 오버코트, 레인코트 (면이나 인조섬유)' },
    { code: '6202.90.0000', desc: '여성용 오버코트, 레인코트' },
    { code: '6105.10.0000', desc: '남성용 셔츠 (면으로 만든 것, 니트/편물)' },
    { code: '6205.20.0000', desc: '남성용 셔츠 (면으로 만든 것, 직물)' },
    { code: '6110.20.0000', desc: '스웨터, 풀오버 (면으로 만든 것)' },
    { code: '6211.33.0000', desc: '남성용 운동복 (인조섬유로 만든 것)' }
];

// 1. 페이지 로드 시 모달 HTML을 body에 동적으로 추가
document.addEventListener('DOMContentLoaded', function() {
    createHsCodeModal();
});

function createHsCodeModal() {
    // 이미 모달이 있으면 생성하지 않음
    if (document.getElementById('hsCodeModal')) return;

    const modalHtml = `
    <div id="hsCodeModal" class="hscode-modal-overlay">
        <div class="hscode-modal-content">
            <div class="hscode-modal-header">
                <span class="hscode-modal-title">HS부호 조회 (의류)</span>
                <button type="button" class="hscode-btn-close" onclick="closeHsCodePopup()">&times;</button>
            </div>
            <div class="hscode-search-box">
                <input type="text" id="txtHsSearch" class="hscode-input" placeholder="품명(예: 티셔츠, 바지) 또는 코드" onkeyup="if(window.event.keyCode==13){filterHsCode()}">
                <button type="button" class="btn-blue" onclick="filterHsCode()">검색</button>
            </div>
            <div class="hscode-list-container">
                <table class="hscode-table">
                    <colgroup>
                        <col style="width: 140px;">
                        <col style="width: auto;">
                    </colgroup>
                    <thead>
                        <tr>
                            <th>HS코드</th>
                            <th>품명</th>
                        </tr>
                    </thead>
                    <tbody id="hsCodeListBody">
                        </tbody>
                </table>
            </div>
        </div>
    </div>`;

    document.body.insertAdjacentHTML('beforeend', modalHtml);
}

// 2. 팝업 열기
function openHsCodePopup(inputId) {
    targetInputId = inputId; // 대상 input ID 저장

    // 초기 데이터 로드
    renderHsCodeList(HS_CODE_DATA);

    // 검색어 초기화
    const searchInput = document.getElementById('txtHsSearch');
    if(searchInput) {
        searchInput.value = '';
        searchInput.focus();
    }

    // 모달 보이기
    const modal = document.getElementById('hsCodeModal');
    if (modal) {
        modal.style.display = 'flex';
    }
}

// 3. 팝업 닫기
function closeHsCodePopup() {
    const modal = document.getElementById('hsCodeModal');
    if (modal) modal.style.display = 'none';
}

// 4. 리스트 렌더링
function renderHsCodeList(data) {
    const tbody = document.getElementById('hsCodeListBody');
    tbody.innerHTML = '';

    if (data.length === 0) {
        tbody.innerHTML = '<tr><td colspan="2" style="text-align:center; padding: 20px;">검색 결과가 없습니다.</td></tr>';
        return;
    }

    data.forEach(item => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td style="font-weight:bold; color:#0056b3; letter-spacing: 0.5px;">${item.code}</td>
            <td style="text-align: left;">${item.desc}</td>
        `;
        // 클릭 이벤트
        tr.onclick = function() {
            selectHsCode(item.code);
        };
        tbody.appendChild(tr);
    });
}

// 5. 검색 필터링
function filterHsCode() {
    const keyword = document.getElementById('txtHsSearch').value.toLowerCase().replace(/\s/g, ''); // 공백제거 후 비교

    const filtered = HS_CODE_DATA.filter(item => {
        const cleanCode = item.code.replace(/\./g, ''); // 점(.) 뺀 숫자로도 검색 가능하게
        const cleanDesc = item.desc.replace(/\s/g, '').toLowerCase();
        
        return item.code.includes(keyword) || 
               cleanCode.includes(keyword) || 
               cleanDesc.includes(keyword);
    });

    renderHsCodeList(filtered);
}

// 6. 항목 선택 시 동작
function selectHsCode(code) {
    if (targetInputId) {
        const targetInput = document.getElementById(targetInputId);
        if (targetInput) {
            
            // [중요] 선택된 포맷(6109.10.1000)을 그대로 넣을지, 숫자만 넣을지 결정
            // 만약 숫자만 넣고 싶다면 아래 주석을 해제하세요.
            // code = code.replace(/\./g, ''); 
            
            targetInput.value = code;

            // 유효성 검사 트리거 (input 이벤트 발생시켜서 자동계산 등이 돌게 함)
            targetInput.dispatchEvent(new Event('input', { bubbles: true }));
        }
    }
    closeHsCodePopup();
}