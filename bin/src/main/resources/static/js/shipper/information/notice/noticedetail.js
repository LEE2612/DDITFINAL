/**
 * 공지사항 상세 조회 - 토큰 불필요 (공개 게시판)
 */

let isEditMode = false; // 수정 모드 플래그
let currentBoard = null; // 현재 게시글 데이터 저장

// 페이지 로드 시 상세 정보 가져오기
document.addEventListener('DOMContentLoaded', async () => {
    const urlParams = new URLSearchParams(window.location.search);
    const bdId = urlParams.get('bdId');

    if (!bdId) {
        alert('게시글 번호가 없습니다.');
        location.href = '/client/information/notice/noticelist';
        return;
    }

    await loadBoardDetail(bdId);
});

// 게시글 상세 정보 로드 함수
async function loadBoardDetail(bdId) {
    try {
        const response = await axios.get(`/rest/board/detail?bdId=${bdId}`);
        currentBoard = response.data;
        displayBoardDetail(currentBoard);

    } catch (error) {
        console.error('상세 조회 실패:', error);

        if (error.response?.status === 404) {
            alert('게시글을 찾을 수 없습니다.');
            location.href = '/client/information/notice/noticelist';
        } else {
            alert('게시글을 불러오는 중 오류가 발생했습니다.');
        }
    }
}

// 화면에 데이터 표시 함수
function displayBoardDetail(board) {
    if (isEditMode) {
        // 수정 모드: input/textarea로 변경
        document.querySelector('#bdTitle').innerHTML =
            `<input type="text" class="input-text" id="editTitle" value="${board.bdTitle || ''}" style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 4px;">`;

        document.querySelector('#bdWriter').textContent = board.bdWriter || '';
        document.querySelector('#bdRegdate').textContent = board.bdRegdate || '';
        document.querySelector('#bdViewcnt').textContent = board.bdViewcnt || '0';
        document.querySelector('#bdModdate').textContent = board.bdModdate || '-';

        if (board.fileList && board.fileList.length > 0) {
            const fileListHtml = board.fileList.map(file =>
                `<a href="/download/${file.id}" class="file-link">${file.fileName}</a>`
            ).join('');
            document.querySelector('#fileList').innerHTML = fileListHtml;
        } else {
            document.querySelector('#fileList').innerHTML = '<span style="color: #999;">첨부파일 없음</span>';
        }

        document.querySelector('#bdCont').innerHTML =
            `<textarea id="editCont" style="width: 100%; min-height: 400px; padding: 15px; border: 1px solid #ddd; border-radius: 4px; line-height: 1.8; font-size: 13px;">${board.bdCont || ''}</textarea>`;

    } else {
        // 조회 모드: 일반 텍스트
        document.querySelector('#bdTitle').textContent = board.bdTitle || '';
        document.querySelector('#bdWriter').textContent = board.bdWriter || '';
        document.querySelector('#bdRegdate').textContent = board.bdRegdate || '';
        document.querySelector('#bdViewcnt').textContent = board.bdViewcnt || '0';
        document.querySelector('#bdModdate').textContent = board.bdModdate || '-';

        if (board.fileList && board.fileList.length > 0) {
            const fileListHtml = board.fileList.map(file =>
                `<a href="/download/${file.id}" class="file-link">${file.fileName}</a>`
            ).join('');
            document.querySelector('#fileList').innerHTML = fileListHtml;
        } else {
            document.querySelector('#fileList').innerHTML = '<span style="color: #999;">첨부파일 없음</span>';
        }

        document.querySelector('#bdCont').textContent = board.bdCont || '';
    }
}

// 삭제/취소 버튼 이벤트 (하나로 통합)
document.querySelector('.detail-btn.delete').addEventListener('click', async () => {
    // 수정 모드일 때는 취소 동작
    if (isEditMode) {
        if (confirm('수정을 취소하시겠습니까?')) {
            isEditMode = false;
            displayBoardDetail(currentBoard);
            document.querySelector('.detail-btn.edit').textContent = '수정';
            document.querySelector('.detail-btn.delete').textContent = '삭제';
        }
        return; // 취소 처리 후 반드시 종료
    }

    // 수정 모드 아닐 때는 삭제 동작
    if (!confirm('정말 삭제하시겠습니까?')) return;

    try {
        const urlParams = new URLSearchParams(window.location.search);
        const bdId = urlParams.get('bdId');
        const token = localStorage.getItem('accessToken');

        if (!token) {
            alert('로그인이 필요합니다.');
            location.href = '/login';
            return;
        }

        const response = await axios.delete(`/rest/board/delete?bdId=${bdId}`, {
            headers: {
                'Authorization': `Bearer ${token}`
            }
        });

	    if(response.data === 'Y'){
			alert('삭제되었습니다.');
			location.href = '/client/information/notice/noticelist';
		} else {
			alert('삭제 권한이 없습니다.');
		}
        

    } catch (error) {
        alert('삭제 중 오류가 발생했습니다.');
    }
});

// 수정/저장 버튼 이벤트
document.querySelector('.detail-btn.edit').addEventListener('click', () => {
    if (!isEditMode) {
        // 조회 모드 → 수정 모드
        isEditMode = true;
        displayBoardDetail(currentBoard);
        document.querySelector('.detail-btn.edit').textContent = '저장';
        document.querySelector('.detail-btn.delete').textContent = '취소';
    } else {
        // 수정 모드 → 저장
        saveBoard();
    }
});

// 게시글 저장 함수
async function saveBoard() {
    try {
        const token = localStorage.getItem('accessToken');

        if (!token) {
            alert('로그인이 필요합니다.');
            location.href = '/login';
            return;
        }

        const urlParams = new URLSearchParams(window.location.search);
        const bdId = urlParams.get('bdId');

        const updatedTitle = document.querySelector('#editTitle').value;
        const updatedContent = document.querySelector('#editCont').value;

        if (!updatedTitle.trim()) {
            alert('제목을 입력해주세요.');
            return;
        }

        if (!updatedContent.trim()) {
            alert('내용을 입력해주세요.');
            return;
        }

        const response = await axios.put('/rest/board/modify', {
            bdId: bdId,
            bdTitle: updatedTitle,
            bdCont: updatedContent
        }, {
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            }
        });

        if (response.data === 'Y') {
            alert('수정되었습니다.');
            isEditMode = false;
            await loadBoardDetail(bdId);
            document.querySelector('.detail-btn.edit').textContent = '수정';
            document.querySelector('.detail-btn.delete').textContent = '삭제';
        } else {
            alert('수정에 실패했습니다.');
        }

    } catch (error) {
        console.error('수정 실패:', error);
        alert('수정 중 서버 오류가 발생했습니다.');
    }
}