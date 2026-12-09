# Only export CUDA paths when a CUDA toolkit directory actually exists.
if [[ "$(uname -s)" == "Linux" ]]; then
  local _cuda_dir=""
  if [[ -d "/usr/local/cuda" ]]; then
    _cuda_dir="/usr/local/cuda"
  elif [[ -d "/usr/local/cuda-12.9" ]]; then
    _cuda_dir="/usr/local/cuda-12.9"
  fi
  if [[ -n "$_cuda_dir" ]]; then
    path_prepend_if_exists "${_cuda_dir}/bin"
    if [[ -d "${_cuda_dir}/lib64" && ":${LD_LIBRARY_PATH:-}:" != *":${_cuda_dir}/lib64:"* ]]; then
      export LD_LIBRARY_PATH="${_cuda_dir}/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
  fi
  unset _cuda_dir
fi
