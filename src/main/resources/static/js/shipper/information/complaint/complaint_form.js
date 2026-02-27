/**
 * 민원사항 등록/수정 - axios + async/await + JWT 방식
 */

let fileBuffer = [];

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
    } catch (e) {
        console.error('JWT 파싱 실패:', e);
        return null;
    }
}

window.addEventListener('DOMContentLoaded', function() {
    const token = localStorage.getItem('accessToken');
    if (token) {
        const payload = parseJwt(token);
        if (payload && payload.realUser) {
            const bdWriterInput = document.querySelector('#bdWriter');
            if (bdWriterInput) {
                bdWriterInput.value = payload.realUser.memName;
            }
        }
    }
});

function toggleSecret(radio) {
    const pwInput = document.querySelector('#bdPwd');
    const bdSecyn = document.querySelector('#bdSecyn');

    if (radio.value === 'Y') {
        pwInput.disabled = false;
        pwInput.focus();
        bdSecyn.value = 'Y';
    } else {
        pwInput.disabled = true;
        pwInput.value = '';
        bdSecyn.value = 'N';
    }
}

function handleFileSelect(inputElement) {
    const files = inputElement.files;
    if (files != null && files.length > 0) {
        for (let i = 0; i < files.length; i++) {
            fileBuffer.push(files[i]);
        }
        updateFileInputAndRender();
    }
    inputElement.value = "";
}

function removeFile(targetIndex) {
    fileBuffer.splice(targetIndex, 1);
    updateFileInputAndRender();
}

function updateFileInputAndRender() {
    const dataTransfer = new DataTransfer();
    fileBuffer.forEach(file => dataTransfer.items.add(file));
    document.querySelector('#fileInput').files = dataTransfer.files;
    renderFileList();
}

function renderFileList() {
    const listContainer = document.querySelector('#newFileList');
    listContainer.innerHTML = "";
    if (fileBuffer.length === 0) return;

    fileBuffer.forEach((file, index) => {
        const div = document.createElement('div');
        div.className = 'selected-file-item';
        div.innerHTML =
            '<span>' +
                '<i class="fas fa-paperclip" style="color:#aaa; margin-right:5px;"></i> ' +
                file.name + ' ' +
                '<span style="color:#999; font-size:11px;">(' + formatBytes(file.size) + ')</span>' +
            '</span>' +
            '<button type="button" class="btn-file-remove" onclick="removeFile(' + index + ')">' +
                '<i class="fas fa-times"></i>' +
            '</button>';
        listContainer.appendChild(div);
    });
}

function formatBytes(bytes, decimals = 2) {
    if (bytes === 0) return '0 Bytes';
    const k = 1024;
    const dm = decimals < 0 ? 0 : decimals;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(dm)) + ' ' + sizes[i];
}

document.querySelector('#writeForm').addEventListener('submit', async function(e) {
    e.preventDefault();

    const title    = document.querySelector('input[name="bdTitle"]').value;
    const content  = document.querySelector('textarea[name="bdCont"]').value;
    const bdType   = document.querySelector('input[name="bdType"]').value;
    const bdSecyn  = document.querySelector('#bdSecyn').value;
    const isSecret = bdSecyn === 'Y';
    const bdPwd    = document.querySelector('#bdPwd').value;

    if (!title.trim())   { alert('제목을 입력해주세요.');   return; }
    if (!content.trim()) { alert('내용을 입력해주세요.');   return; }

    if (isSecret && bdPwd.length !== 4) {
        alert('비밀번호 숫자 4자리를 입력해주세요.');
        document.querySelector('#bdPwd').focus();
        return;
    }

    if (!confirm('민원사항을 등록하시겠습니까?')) return;

    try {
        const token = localStorage.getItem('accessToken');
        if (!token) {
            alert('로그인이 필요합니다.');
            location.href = '/login';
            return;
        }

        const packedCont = isSecret ? content + '||PWD:' + bdPwd : content;
        
        const formData = new FormData();
        formData.append('bdType', bdType);
        formData.append('bdTitle', title);
        formData.append('bdCont', packedCont);
        formData.append('bdSecyn', isSecret ? 'Y' : 'N');
        
        if(typeof fileBuffer != 'undefined' && fileBuffer.length > 0){
			fileBuffer.forEach((file, index) => {
				formData.append(`file${index}`, file);
			});
		}
		
		const response = await axios({
			method: 'post',
			url: '/rest/board/create',
			data: formData, 
			headers: {
				'Authorization': 'Bearer ' + token,
				'Content-Type': 'multipart/form-data'
			}
		});

        if (response.data === 'success') {
            alert('등록되었습니다.');
            location.href = '/client/information/complaint/complaint_list';
        } else {
            alert('등록에 실패했습니다.');
        }

    } catch (error) {
        console.error('Error:', error);
        if (error.response?.status === 401) {
            alert('로그인이 만료되었습니다. 다시 로그인해주세요.');
            location.href = '/login';
        } else {
            alert('오류가 발생했습니다: ' + (error.response?.data || error.message));
        }
    }
});